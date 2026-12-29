---
title: "AS-IS — инвентаризация"
status: review
mvp: true
source: "../../.dep/.blueprint/80-roadmap/baseline.md"
---

# AS-IS — инвентаризация

Снимок branch blueprint, HEAD f60611b728051fb568bfb23d79707cbc03853eb5, 2026-12-20. Статический анализ; версии реальной установки, macOS build, сетевые/cloud действия не проверены. Не читались пользовательские configs/SSH keys/credentials.

| Артефакт | Наблюдение с пределом проверки |
|---|---|
| [Package.swift](../../Package.swift), [App.swift](../../Sources/RcloneMac/App.swift) | Один executable target RcloneMac, macOS13+, Swift tools 5.9. WindowGroup Dashboard. |
| [Engine.swift](../../Sources/RcloneMac/Engine.swift) Model, QueueJob, Stats, Transfer | Process copy/sync/move, RC random loopback port, poll 0.5s, local pause SIGSTOP/CONT, speed limit, stop via interrupt/RC quit; session-only queue, auto-next after success, one process. Config/default binary fields in memory; no dedicated durable profile store. |
| [ArgumentEditor.swift](../../Sources/RcloneMac/ArgumentEditor.swift) transferArguments | Long flags one per line, attached values, blocked prefixes, excludes; Stable Drive preset. Not dynamic command capability catalogue, no managed versions. |
| [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift) | Transfer/Queue/Explorer/Logs/Settings, chart, stats, confirmation sync/move, UI queue restricted copy/dry-run; single connection and one ExplorerState; changes reset browser. |
| [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift) | Local Process or ssh BatchMode with literal shell escaping, RC forwarding; independent stdout/stderr drain; lsjson; duplicate/invalid filter; cat download staged with size checks; rcat/moveto upload for SSH; symlink upload explicitly rejected. |
| [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift) | Navigation history/forward, selection, generation/task cancellation, clipboard, preview, upload/copy/move. paste transfer uses first item io, name conflict rejects; no persistent queue integration. |
| [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift) | Single location connection tied to Model, breadcrumb/path, list/grid, name substring filter, sort name/size/mtime, Quick Look, context commands, upload/download, mkdir/moveto/deletefile/purge, duplicate hidden count, mutation disabled during active transfer. Only tiles/iconSize AppStorage. |
| [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift) | UTType detection, private thumbnail actor NSCache 64MiB, max 3, remote cat ranges 16MiB photo/4+1MiB video, sparse file, ImageIO/AVFoundation and optional ffmpeg; temporary preview downloads. No persistent cache/TTL demonstrated. |
| [ExplorerDrag.swift](../../Sources/RcloneMac/ExplorerDrag.swift) | NSFilePromiseProvider remote download to Finder, upload URL, internal move unless Option; no safe multi-connection routing demonstrated. |
| [build.sh](../../build.sh), [README.md](../../README.md) | Shell creates dist/CloudRelay.app, version 0.4.0 and ad hoc sign; README v0.3. Existing README describes Linux syntax verification, not current macOS runtime. |

## Сверка ветки devblue от 2026-12-29

Сравнение `f60611b` и `cee56fc` подтвердило совпадение `Sources/`, `Package.swift`, `build.sh`, `Assets/` и `rclone-tui/`. В корневом README удалена ссылка на старый путь документации TUI. Таблица исторического снимка применима к исходникам текущей ветки.

В Dashboard выбор локального пути через системный диалог доступен для поля источника. Выбор папки назначения из ветки `skls` отсутствует в Transfer на `devblue`. Загрузку файла из контекстного меню Explorer описывает [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift). Для этих путей проверен код. Поведение приложения и операции с облаком требуют запуска.

## Данные и состояние AS-IS
QueueJob: UUID, source, destination, operation, threads, checkers, dry, host, extra; in-memory array. CloudEntry: ModTime?, MimeType?, Name, Path, IsDir, Size; identity Path. Stats optional bytes/totalBytes/speed/eta/transfers/totalTransfers/errors/transferring. Transfer identity name. Sample date/speed, max 120 samples. Model has published binary, source/destination, threads/checkers, remotes, flags/excludes, host, limit, status, queue/state; logs per UUID under ~/Library/Logs/RcloneMac. Explorer clipboard/state transient; only UI tile prefs AppStorage. No database schema, durable registry, ACL or worker observed. No actual rclone.conf data examined.

## Вне текущего рефакторинга
В снимок основного Swift-приложения входят корневой Package.swift и Sources/RcloneMac. Исторические проекты вынесены отдельно: [RcloneMac](../../RcloneMac/README.md) 0.1, [rclone-tui](../../rclone-tui/README.md) 0.1 и архивы .legacy. README Python-утилиты описывает отдельный CLI и собственный каталог логов. Корневой SwiftPM manifest объявляет один GUI target. Связь Python-утилиты с общим состоянием CloudRelay и реализация REQ-013 в этом снимке отсутствуют. Runtime этих артефактов в рамках снимка не проверялся.
