# Приёмка и тестовые сценарии

Сохраняем AC-001–AC-012 из [Blueprint testing](../.blueprint/40-development-guidelines/testing.md). Здесь — рабочие проверки для checkpoint. Все пока **открыты**: существующий код подтверждён статически, функциональный runtime не проверялся.

| AC | Checkpoint | Обязательный сценарий | Evidence / критерий pass |
|---|---|---|---|
| AC-001 | CP-03, CP-10 | Local copy при VPS offline; 2 SSH profile разные remotes; auth/hostkey/connection failure; possible start then disconnect | Typed error, false success отсутствует, local unaffected, unknown outcome после запуска |
| AC-002 | CP-04, CP-10 | Две stable/beta установки, select/update/rollback, invalid package/failed auth Mac+test VPS | Предыдущая версия/config intact, source verified, capabilities scoped |
| AC-003 | CP-05, CP-10 | Args с Unicode/пробелами/кавычками, include/exclude, invalid/managed flags, dry run, plan revision | Exact argv fixture, scope/digest validation, dry-run data unchanged |
| AC-004 | CP-02 | Создать все 6 профилей, compose snapshot, restart, change Transfer, archive ref, import conflict | Stable UUID/revisions, immutable job, valid graph, backup/restore |
| AC-005 | CP-06, CP-10 | Concurrent limits, priority/DAG, overlap locks, crash at start boundaries, retry/cancel | No double launch/unsafe autoretry, durable state, blocked dependencies, unknown explicit |
| AC-006 | CP-06 | RC fail while process runs, missing total, parallel telemetry, history reopen | Per-job stats isolated, no false 100%, definitive result separate from telemetry |
| AC-007 | CP-07, CP-10 | Mac→approved stage→A,B; one upload; single target fail; unknown capability | Fake byte counter and supported real test measured, stage/source retained until proven allowed cleanup |
| AC-008 | CP-08, CP-09 | Tabs/two panes independent, stale generation, four views, 5 filters, recursive search | Endpoint/selection isolated, old response cannot overwrite pane, performance evidence |
| AC-009 | CP-08, CP-10 | Mac/VPS/cloud operations, DnD/Finder, batch rename, link/alias/shortcut/duplicate, conflicts/traversal | Safe identity, unsupported action disabled, per-file partial results, no accidental target delete |
| AC-010 | CP-09, CP-10 | Local/remote supported media, range budgets, size consent, cancel/low disk, TTL | No automatic full oversized download, quota respected, fallback icons, cleanup only own resources |
| AC-011 | CP-02, CP-04, CP-10 | JSON interrupted write/recovery, Keychain refs, secret fixture import/export/log, backup before config change | Valid state or recovery, no secret leak, previous config recovered |
| AC-012 | CP-01, CP-10 | Swift module build/test; macOS release build/open; migration/rollback, unchanged external configs | Actual commands + build version, app opens, stable regression fixture |

## Regression pack — existing functionality (проверить CP-01 и повторить при CP-10)

- Local test files → copy/dry-run, same path guard; no real cloud mutations.
- Basic form defaults + exclude and flag presets compile correctly.
- Queue add/remove/run next, user confirmation stop / sync/move; no destructive real path tests.
- RC telemetry, bandwidth limit, per-file stats, logs (synthetic fake events when real rclone unavailable).
- Explorer navigation/history/filter/sort/selection, mkdir/rename/copy/paste/delete within fresh fixture folder.
- File download staging and sizes; upload/drop/file promise tests local or fake, not actual user's files.
- Native photo/video thumbnails and Quick Look temp cleanup on test files.
- App build/package/version and opening on Mac, Settings/sidebar UI.

## Test execution rules

1. Start with unit tests and fake transports (deterministic outputs, errors, timers, expected argv); use test-owned temporary folders with path assertions.
2. Local integration: disposable temp fixtures, explicitly configured local rclone instance. Compare bytes/checksum, capture exit, no reading private config.
3. SSH/cloud integration executes only on owner-approved disposable endpoints with explicit path; preserve real config, no login/token values in logs. Lack of test access = blocked integration, not pass.
4. Build gate: check manifest, run swift test after test targets exist, swift build -c release, package .app using build.sh (only workspace), launch and confirm clean local workflow. Report SDK/OS/version and command exit.
5. Record actual logs/results in PROGRESS, redact secrets. A checklist item may be done only within its evidence scope.

## Performance measurements (targets, not actual results)

| Metric | Target | Protocol |
|---|---|---|
| Initial visible rows | ≤500ms after 10k synthetic listing fixture arrival | record hardware/OS, size, start/end timestamps |
| Cancellation UI feedback | ≤500ms | controlled blocked network/thumbnail mock, UI response time |
| Startup | ≤2s with 1k history + 100 profiles | repeated clean-start sample & measurement |
| Thumbnail memory/disk | default 64/512 MiB | bounded actor/LRU and stress counters |
| Remote photo/video thumbnails | default 16/5 MiB read | byte counters / fake range and actual supported provider |
| Preview temp cap | default 2 GiB, large consent >100 MiB or unknown | fixture sizes/low disk/cleanup checks |

Unmeasured targets not presented as achievement. Release gate no known data-loss/security regression and all obligatory acceptance results verified; unsupported provider limitations explicitly documented.
