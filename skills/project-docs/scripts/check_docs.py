#!/usr/bin/env python3
"""Read-only structural check for project-docs; never edits source files."""
import argparse
import hashlib
import re
from pathlib import Path
from urllib.parse import unquote, urlsplit

ID = re.compile(r"[A-Za-z][A-Za-z0-9]*(?:-[A-Za-z0-9]+)*-\d+(?:\.\d+)*")
REQ = re.compile(r"REQ-\d+")
LINK = re.compile(r"\[[^\]\n]*\]\(([^)\n]+)\)")
FENCE = re.compile(r"^\s*(?:\x60{3,}|~{3,})")
CHECK = re.compile(r"^\s*[-*]\s+\[([ xX])\]\s+([A-Za-z][A-Za-z0-9.-]+)(?=\s|:|$)")
META = re.compile(r"^([A-Za-z_][A-Za-z0-9_-]*):\s*(.*)$")
DONE = {"implemented-static", "verified"}
SKIPPABLE = {"deferred", "cancelled"}
OPEN = {"planned", "pending", "blocked", "in-progress", "partial"} | SKIPPABLE
EMPTY = {"", "-", "none", "n/a", "null", "\u2014", "\u2013"}


def blueprint_paths(root):
    return [p for p in (root / ".dep" / ".blueprint", root / ".blueprint") if p.is_dir()]


def fingerprint(root):
    digest = hashlib.sha256()
    paths = blueprint_paths(root)
    if not paths:
        return "NO_BLUEPRINT"
    for base in paths:
        for p in sorted(base.rglob("*")):
            if p.name in {".DS_Store", ".git"} or not (p.is_file() or p.is_symlink()):
                continue
            digest.update(p.relative_to(root).as_posix().encode("utf-8"))
            digest.update(b"\0")
            if p.is_symlink():
                digest.update(str(p.readlink()).encode("utf-8"))
            else:
                digest.update(hashlib.sha256(p.read_bytes()).digest())
            digest.update(b"\0")
    return digest.hexdigest()


def unquote_text(s):
    return s.strip().strip(chr(96)).strip('"').strip("'")


def body_without_fences(text):
    inside = False
    out = []
    for line in text.splitlines():
        if FENCE.match(line):
            inside = not inside
            continue
        if not inside:
            out.append(line)
    return "\n".join(out)


def frontmatter(text):
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return {}
    out = {}
    for line in lines[1:]:
        if line.strip() == "---":
            return out
        m = META.match(line)
        if m:
            out[m.group(1)] = unquote_text(m.group(2))
    return {}


def cells(line):
    return [unquote_text(x) for x in line.strip().strip("|").split("|")]


def table_rows(text, required):
    """Find Markdown tables with headers containing the canonical keys."""
    lines = text.splitlines()
    for i, line in enumerate(lines):
        if not line.lstrip().startswith("|"):
            continue
        head = [x.lower() for x in cells(line)]
        if not required.issubset(head) or i + 1 >= len(lines):
            continue
        if not re.match(r"^\s*\|\s*:?-+", lines[i + 1]):
            continue
        for row in lines[i + 2:]:
            if not row.lstrip().startswith("|"):
                break
            values = cells(row)
            if len(values) == len(head):
                yield dict(zip(head, values))


def check(root, expected=None):
    errors, warnings = [], []
    files = []
    for name in ("docs", "handbook"):
        folder = root / name
        if not (folder / "README.md").is_file():
            errors.append(f"missing {name}/README.md")
        if folder.is_dir():
            files.extend(p for p in folder.rglob("*.md") if not p.is_symlink())
    for path in ("handbook/adr/README.md", "handbook/roadmap/README.md",
                 "handbook/roadmap/stages/README.md", "handbook/roadmap/todo-checklist.md",
                 "handbook/context/README.md"):
        if not (root / path).is_file():
            errors.append(f"missing {path}")

    texts = {}
    links = 0
    for p in sorted(files):
        rel = p.relative_to(root)
        try:
            raw = p.read_text(encoding="utf-8")
        except (UnicodeError, OSError) as e:
            errors.append(f"{rel}: cannot read: {e}")
            continue
        meta = frontmatter(raw)
        for key in ("title", "status"):
            if not meta.get(key):
                errors.append(f"{rel}: missing metadata {key}")
        if "mvp" not in meta:
            warnings.append(f"{rel}: missing mvp metadata (legacy/ADR may omit)")
        if not meta.get("source"):
            warnings.append(f"{rel}: missing source metadata; verify evidence manually")
        body = body_without_fences(raw)
        texts[p] = body
        for target in LINK.findall(body):
            target = target.strip()
            if not target or target.startswith("#") or target.startswith("//"):
                continue
            if target.startswith("<") and target.endswith(">"):
                target = target[1:-1]
            url = urlsplit(target)
            if url.scheme:
                continue
            path = unquote(url.path)
            if not path:
                continue
            links += 1
            # Markdown site-relative URLs are ambiguous in repository docs.
            dst = root / path.lstrip("/") if path.startswith("/") else p.parent / path
            if not dst.exists():
                errors.append(f"{rel}: broken link -> {target}")

    tasks = {}
    stages = root / "handbook/roadmap/stages"
    standard = {"id", "status", "dependson", "spec", "ac", "evidence"}
    for p, body in texts.items():
        if stages not in p.parents or p.name == "README.md":
            continue
        for row in table_rows(body, standard):
            tid = row["id"]
            if not ID.fullmatch(tid):
                errors.append(f"{p.relative_to(root)}: invalid task ID {tid}")
                continue
            if tid in tasks:
                errors.append(f"duplicate task {tid}")
            tasks[tid] = row
            status = row["status"].lower()
            if status not in DONE | OPEN:
                errors.append(f"{tid}: unsupported canonical status {status}")
            if status in DONE and row["evidence"].lower() in EMPTY:
                errors.append(f"{tid}: checked status without evidence")
            if row["spec"].lower() in EMPTY or row["ac"].lower() in EMPTY:
                errors.append(f"{tid}: missing spec or AC")
    checklist = root / "handbook/roadmap/todo-checklist.md"
    ticks = {}
    for line in texts.get(checklist, "").splitlines():
        m = CHECK.match(line)
        if m and ID.fullmatch(m[2]):
            if m[2] in ticks:
                errors.append(f"duplicate checklist ID {m[2]}")
            ticks[m[2]] = m[1].lower() == "x"
    deps = {}
    if tasks:
        for tid, row in tasks.items():
            status = row["status"].lower()
            if tid not in ticks and status not in SKIPPABLE:
                errors.append(f"{tid}: missing checklist entry")
            elif tid in ticks and ticks[tid] != (status in DONE):
                errors.append(f"{tid}: checklist/status mismatch")
            deps[tid] = set(ID.findall(row["dependson"]))
            for dep in deps[tid]:
                if dep not in tasks:
                    errors.append(f"{tid}: dependency not found in canonical task tables: {dep}")
        # DFS checks task dependency cycles, not inter-stage business constraints.
        visiting, seen = set(), set()
        def visit(t):
            if t in visiting:
                errors.append(f"dependency cycle at {t}")
                return
            if t in seen or t not in tasks:
                return
            visiting.add(t)
            for d in sorted(deps[t]):
                visit(d)
            visiting.remove(t)
            seen.add(t)
        for tid in sorted(tasks):
            visit(tid)
        for tid in ticks.keys() - tasks.keys():
            warnings.append(f"checklist ID {tid} outside canonical task rows; verify manually")
    else:
        warnings.append("no canonical stage tables found: verify task/evidence/dependencies/checklist manually")

    trace = root / "handbook/roadmap/traceability.md"
    trace_req = set()
    if trace in texts:
        # Recognize common English/Russian headings; other formats are manually checked.
        for line in texts[trace].splitlines():
            if line.startswith("|"):
                c = cells(line)
                if c and REQ.fullmatch(c[0]):
                    if c[0] in trace_req:
                        warnings.append(f"duplicate traceability requirement row {c[0]}; check intended mapping")
                    trace_req.add(c[0])
                    if tasks:
                        referenced = set()
                        for value in c[1:]:
                            referenced.update(set(ID.findall(value)) & tasks.keys())
                        if not referenced:
                            errors.append(f"{c[0]}: no canonical task in traceability row")
    else:
        warnings.append("traceability.md absent: perform manual REQ/AC/task mapping review")
    if trace_req:
        expected_req = set()
        for bp in blueprint_paths(root):
            catalog = bp / "00-project/requirements.md"
            if catalog.is_file():
                for line in catalog.read_text(encoding="utf-8").splitlines():
                    if line.startswith("|"):
                        c = cells(line)
                        if c and REQ.fullmatch(c[0]):
                            expected_req.add(c[0])
        for r in expected_req - trace_req:
            errors.append(f"missing requirement in traceability: {r}")

    if expected is not None and fingerprint(root) != expected:
        errors.append("Blueprint fingerprint changed")
    print(f"Markdown files: {len(files)}; local links: {links}; canonical tasks: {len(tasks)}; checklist IDs: {len(ticks)}; requirement rows: {len(trace_req)}")
    for w in warnings:
        print("WARN:", w)
    for e in errors:
        print("ERROR:", e)
    print(f"Structural check: {'FAIL' if errors else 'PASS'} ({len(errors)} errors, {len(warnings)} warnings)")
    print("Not a semantic review or runtime test.")
    return 1 if errors else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path.cwd())
    parser.add_argument("--snapshot-blueprint", action="store_true")
    parser.add_argument("--expect-blueprint-digest")
    args = parser.parse_args()
    root = args.root.resolve()
    if args.snapshot_blueprint:
        print(fingerprint(root))
        return 0
    return check(root, args.expect_blueprint_digest)


if __name__ == "__main__":
    raise SystemExit(main())
