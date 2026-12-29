---
title: "AS-IS — инвентаризация"
status: review
mvp: true
source: "../../blueprint/90-context/project-context-spec.md"
---

# AS-IS — инвентаризация

Снимок branch blueprint, HEAD f60611b728051fb568bfb23d79707cbc03853eb5, 2026-12-20. Статический анализ; версии реальной установки, macOS build, сетевые/cloud действия не проверены. Не читались пользовательские configs/SSH keys/credentials.

| Артефакт | Наблюдение с пределом проверки |
|---|---|
| [Package.swift](../../../Package.swift), [App.swift](../../../Sources/RcloneMac/App.swift) | Один executable target RcloneMac, macOS13+, Swift tools 5.9. WindowGroup Dashboard. |
| [Engine.swift](../../../Sources/RcloneMac/Engine.swift) Model, QueueJob, Stats, Transfer | Process copy/sync/move, RC random loopback port, poll 0.5s, local pause SIGSTOP/CONT, speed limit, stop via interrupt/RC quit; session-only queue, auto-next after success, one process. Config/default binary fields in memory; no dedicated durable profile store. |
| [ArgumentEditor.swift](../../../Sources/RcloneMac/ArgumentEditor.swift) transferArguments | Long flags one per line, attached values, blocked prefixes, excludes; Stable Drive preset. Not dynamic command capability catalogue, no managed versions. |
| [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift) | Transfer/Queue/Explorer/Logs/Settings, chart, stats, confirmation sync/move, UI queue restricted copy/dry-run; single connection and one ExplorerState; changes reset browser. |
| [ExplorerIO.swift](../../../Sources/RcloneMac/ExplorerIO.swift) | Local Process or ssh BatchMode with literal shell escaping, RC forwarding; independent stdout/stderr drain; lsjson; duplicate/invalid filter; cat download staged with size checks; rcat/moveto upload for SSH; symlink upload explicitly rejected. |
| [ExplorerState.swift](../../../Sources/RcloneMac/ExplorerState.swift) | Navigation history/forward, selection, generation/task cancellation, clipboard, preview, upload/copy/move. paste transfer uses first item io, name conflict rejects; no persistent queue integration. |
| [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift) | Single location connection tied to Model, breadcrumb/path, list/grid, name substring filter, sort name/size/mtime, Quick Look, context commands, upload/download, mkdir/moveto/deletefile/purge, duplicate hidden count, mutation disabled during active transfer. Only tiles/iconSize AppStorage. |
| [ExplorerMedia.swift](../../../Sources/RcloneMac/ExplorerMedia.swift) | UTType detection, private thumbnail actor NSCache 64MiB, max 3, remote cat ranges 16MiB photo/4+1MiB video, sparse file, ImageIO/AVFoundation and optional ffmpeg; temporary preview downloads. No persistent cache/TTL demonstrated. |
| [ExplorerDrag.swift](../../../Sources/RcloneMac/ExplorerDrag.swift) | NSFilePromiseProvider remote download to Finder, upload URL, internal move unless Option; no safe multi-connection routing demonstrated. |
| [build.sh](../../../build.sh), [README.md](../../../README.md) | Shell creates dist/CloudRelay.app, version 0.4.0 and ad hoc sign; README v0.3. Existing README describes Linux syntax verification, not current macOS runtime. |

## Данные и состояние AS-IS
QueueJob: UUID, source, destination, operation, threads, checkers, dry, host, extra; in-memory array. CloudEntry: ModTime?, MimeType?, Name, Path, IsDir, Size; identity Path. Stats optional bytes/totalBytes/speed/eta/transfers/totalTransfers/errors/transferring. Transfer identity name. Sample date/speed, max 120 samples. Model has published binary, source/destination, threads/checkers, remotes, flags/excludes, host, limit, status, queue/state; logs per UUID under ~/Library/Logs/RcloneMac. Explorer clipboard/state transient; only UI tile prefs AppStorage. No database schema, durable registry, ACL or worker observed. No actual rclone.conf data examined.

## Вне текущего рефакторинга
В снимок основного Swift-приложения входят корневой Package.swift и Sources/RcloneMac. Исторические проекты вынесены отдельно: [RcloneMac](../../../RcloneMac/README.md) 0.1, [rclone-tui](../../../rclone-tui/README.md) 0.1 и архивы .legacy. README Python-утилиты описывает отдельный CLI и собственный каталог логов. Корневой SwiftPM manifest объявляет один GUI target. Связь Python-утилиты с общим состоянием CloudRelay и реализация REQ-013 в этом снимке отсутствуют. Runtime этих артефактов в рамках снимка не проверялся.

## Сверка skls от 2026-12-29

Снимок исходников `b9edf04`. По сравнению с `f60611b` среди файлов приложения изменился Dashboard.swift. Transfer получил кнопку **Mac folder**. Подтверждение системного диалога записывает локальный путь и устанавливает `copy`. Обработчик сохраняет выбранный SSH host. Model.start передаёт оба пути выбранному исполнителю, поэтому при SSH путь назначения интерпретируется на VPS.

[Справка по сценарию](../../docs/reference/mac-folder-download.md). Код обработчика и цепочка запуска прочитаны. Поведение диалога и передачи на macOS требует дымовой проверки.

## Текущий снимок skls

Ревизия `c354b97cc467e4c5e8850fe48124dbded27aff49`. Снимок выше сохранён для истории. Изменения после него прослежены от точек входа до обработчиков. `swift build` прошёл на macOS. Поведение GUI, Touch Bar и передач по SSH или через облачные remotes требует отдельной проверки.

| Область | Факт реализации |
|---|---|
| Transfer | Выбор папки Mac устанавливает Copy. Пустое поле SSH host оставляет пути локальному rclone, заполненное передаёт их исполнителю на VPS. [Dashboard](../../../Sources/RcloneMac/Dashboard.swift), [Engine](../../../Sources/RcloneMac/Engine.swift), [ExplorerIO](../../../Sources/RcloneMac/ExplorerIO.swift). |
| Аргументы | Flags, Exclusions и Manual. Выбор исключений хранится в памяти по источнику и подключению. Start и Queue используют один сборщик, очередь сохраняет собранные аргументы. [ArgumentEditor](../../../Sources/RcloneMac/ArgumentEditor.swift), [TransferOptions](../../../Sources/RcloneMac/TransferOptions.swift), [SourceExclusionBrowser](../../../Sources/RcloneMac/SourceExclusionBrowser.swift). |
| Интерфейс | Панель инструментов, Touch Bar и кнопки Transfer используют общий диспетчер действий Dashboard. Пресет, тема, акцент, параметры прозрачности и ширина боковой панели имеют ключи AppStorage. [Dashboard](../../../Sources/RcloneMac/Dashboard.swift), [RelayCommand](../../../Sources/RcloneMac/RelayCommand.swift), [RelayAppearance](../../../Sources/RcloneMac/RelayAppearance.swift). |
| Точки входа и хранение | Один SwiftPM executable с macOS GUI. Очередь, параметры передачи и визуальные исключения существуют в памяти. Параметры внешнего вида хранятся локально. [Manifest](../../../Package.swift), [Engine](../../../Sources/RcloneMac/Engine.swift). |

[Справка по текущему GUI](../../docs/reference/README.md) · [Журнал проверок](verification.md)
