---
title: "Пользователь и интерфейс"
status: review
mvp: true
source: "../../.dep/.blueprint/50-user/README.md"
---

# Пользователь и интерфейс

Целевой пользовательский контракт macOS GUI. В текущей сборке доступны Transfer, Queue, Explorer, Logs и Settings. Панель инструментов и Touch Bar используют общие действия Dashboard. Подробности в [справке реализации](../reference/README.md) и [справке по параметрам Transfer](../reference/transfer-options.md).



Один пользователь, без аккаунтов CloudRelay. Нативный GUI следует соглашениям macOS и поддерживает клавиатурные действия, VoiceOver, светлую и тёмную темы. [CLI и TUI](../50-terminal/shared-contract.md) покрывают те же пользовательские операции и используют общие профили, очередь, историю и правила безопасности. TUI ориентирован на клавиатурный рабочий процесс с навигацией в духе Neovim и ncdu. В настройках профиля видно, какие изменения применяются везде и какие относятся к оформлению текущего интерфейса. [Контракт настроек](../35-configuration/profiles.md).

| Экран | Основные действия и состояния |
|---|---|
| Dashboard/Transfer | Select Source/Destination/Route, Basic/Advanced/Expert, effective settings, preview/dry-run, submit; unavailable/invalid/confirmation |
| Tasks | Queue/active/history, per-job progress + files, priority/reorder/dependency, attempt logs, control actions only if capability |
| Explorer | Sidebar locations/bookmarks, tabs, two panes, address, back/forward, four views, search/sort, selection, context menu, drag/drop, status; error/empty/stale/loading |
| Connections | Profiles, test/diagnostics, reconnect host; host key workflow, independent location state |
| Rclone Manager | Installations/version/channel, binaries/config, remotes CRUD/auth, update/rollback, config backup |
| Profile Manager | Six typed profile editors, refs/effective values, duplicate/import/export/backup |
| Settings | Queue/concurrency, cache/retention, storage/diagnostics, paths, accessibility and workspace |

## Пользовательские потоки
1. First run: detect binaries → choose existing config (read-only use) → Local workspace → list remotes → copy dry run → approve → follow progress. Missing binary → manual path/install.
2. SSH: add Connection → verify host + auth → capabilities → select VPS rclone/config → browse, download to Mac. Auth error offers reconnect, no data loss or fallback.
3. Explorer transfer: select source in one pane and destination another, choose Copy/Move, preview conflicts/route, submit, monitor; source refresh on outcome. Quick Look may request download consent.
4. Multi-destination: choose source, destinations, executor/stage; preview traffic and steps, confirm; partial outcome shows completed/failed and cleanup options.
5. Restart after interruption: Recovery card lists uncertain tasks; user checks evidence, marks resolved or creates verified retry; no automatic destructive repeat.

Destructive confirmation displays exact connection/remote/path, with per-item or summarized scope and full details; root delete text confirmation. Empty lists distinguish no remotes from failed authorization. Views must retain user selection during background jobs. [Сценарии](../20-features/README.md), [приёмка](../40-development/testing.md).
