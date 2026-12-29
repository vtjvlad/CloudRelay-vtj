#!/usr/bin/env python3
"""Mirror project documentation into the Obsidian vault."""

import json
import os
from pathlib import Path
import re
import tempfile
from urllib.parse import unquote

VAULT = Path(__file__).resolve().parent
ROOT = VAULT.parent
TREES = {
    ROOT / ".dep/.blueprint": VAULT / "blueprint",
    ROOT / "docs": VAULT / "docs",
    ROOT / "handbook": VAULT / "handbook",
}
STATE = VAULT / ".sync-files.json"
MARKDOWN_LINK = re.compile(r"(\]\()(<[^>]+>|[^\s)]+)(?=[\s)])")
SOURCE_FIELD = re.compile(r'^(source:\s*")([^"]+)(")', re.M)
URL_SCHEME = re.compile(r"^[a-z][a-z0-9+.-]*:", re.I)


def remap_link(value, original, copy):
    path, separator, anchor = value.strip("<>").partition("#")
    if not path or URL_SCHEME.match(path) or path.startswith("//"):
        return value

    target = (original.parent / unquote(path)).resolve()
    for tree, destination in TREES.items():
        if target.is_relative_to(tree):
            target = destination / target.relative_to(tree)
            break

    relative = os.path.relpath(target, copy.parent) + separator + anchor
    return f"<{relative}>" if value.startswith("<") or " " in relative else relative


def write_if_changed(destination, data):
    if destination.exists() and destination.read_bytes() == data:
        return
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=destination.parent, delete=False) as temp:
        temp.write(data)
    pending = Path(temp.name)
    try:
        pending.chmod(0o644)
        pending.replace(destination)
    finally:
        pending.unlink(missing_ok=True)


def sync():
    previous = set(json.loads(STATE.read_text())) if STATE.exists() else set()
    current = set()
    for tree in TREES:
        if not tree.is_dir():
            raise FileNotFoundError(tree)

    for tree, destination in TREES.items():
        for original in sorted(tree.rglob("*")):
            if not original.is_file() or original.is_symlink() or original.name == ".DS_Store":
                continue
            copy = destination / original.relative_to(tree)
            if not copy.resolve().is_relative_to(destination):
                raise ValueError(f"Copy path points outside its documentation tree: {copy}")
            data = original.read_bytes()
            if original.suffix.lower() == ".md":
                text = MARKDOWN_LINK.sub(
                    lambda match: match[1] + remap_link(match[2], original, copy),
                    data.decode("utf-8"),
                )
                text = SOURCE_FIELD.sub(
                    lambda match: match[1] + remap_link(match[2], original, copy) + match[3],
                    text,
                )
                data = text.encode("utf-8")
            write_if_changed(copy, data)
            current.add(copy.relative_to(VAULT).as_posix())

    for stale in sorted(previous - current):
        copy = VAULT / stale
        if any(copy.resolve().is_relative_to(destination) for destination in TREES.values()):
            copy.unlink(missing_ok=True)

    write_if_changed(STATE, (json.dumps(sorted(current), ensure_ascii=False, indent=2) + "\n").encode())


if __name__ == "__main__":
    sync()
