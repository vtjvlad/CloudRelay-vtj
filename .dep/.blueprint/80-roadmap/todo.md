---
title: "Декомпозиция задач"
status: review
---

# TODO

Задачи верхнего уровня сохраняют целевой объём. В чек-листе ниже отмечены атомарные части, подтверждённые исходниками. Приёмка родительских задач открыта. Приоритет P0 — blocking foundation/data safety; P1 — обязательные функции MVP. Ссылки REQ/AC раскрыты в [требованиях](../00-project/requirements.md) и [приёмке](../40-development-guidelines/testing.md).

Доказательства завершения по мере выполнения фиксируются в [отчёте проверки](../90-context/verification.md) со ссылкой на задачу и критерий.

| ID | Этап | Приоритет / статус | Зависимости | Требование | Результат и проверка |
|---|---|---|---|---|---|
| T-001 | E0 | P0 planned | — | REQ-012 | Зафиксировать build/smoke исходного app, вынести Domain и interfaces, fake adapter, tests; AC-012 |
| T-002 | E1 | P0 planned | T-001 | REQ-004,REQ-011 | Шесть общих Codable-профилей, refs и функциональные ревизии, привязанные блоки интерфейсов, атомарное хранение, миграции и backup; AC-004,AC-011 |
| T-003 | E1 | P0 planned | T-002 | REQ-004,REQ-011 | Keychain references, export redaction, file permissions, sanitized logs and backup; AC-011 |
| T-004 | E1 | P0 planned | T-001,T-003,T-021 | REQ-001 | Local/SSH Transport, независимые узлы, profiles/diagnostics и typed outcomes через GUI/CLI/TUI; AC-001,AC-013 |
| T-005 | E2 | P1 planned | T-004 | REQ-002 | discover/install/probe side-by-side versions Mac/VPS, verified update/rollback; AC-002 |
| T-006 | E2 | P0 planned | T-003,T-005 | REQ-002,REQ-011 | config/remotes CRUD/auth/backup/restore, lock; AC-002,AC-011 |
| T-007 | E2 | P0 planned | T-005,T-006 | REQ-003 | Basic/Advanced/Expert, dynamic flags, compiler/consent/dry-run; AC-003 |
| T-008 | E2 | P0 planned | T-002,T-004,T-007 | REQ-005 | Job durable state/attempts and recovery, controls, scheduler locks; AC-005 |
| T-009 | E2 | P1 planned | T-008 | REQ-005 | DAG dependencies, priority/parallelism/retry gates and UI; AC-005 |
| T-010 | E2 | P1 planned | T-003,T-008 | REQ-006 | RC/streams, per-job telemetry/history/logs, bounded UI; AC-006 |
| T-011 | E2 | P0 planned | T-006,T-007,T-009,T-010 | REQ-007 | Plan graph + preview and staged transfer, partial/cleanup; AC-007 |
| T-012 | E3 | P1 planned | T-002,T-004,T-011 | REQ-008 | Workspace independent panes/tabs/views, bookmarks, search, cache invalidation; AC-008 |
| T-013 | E3 | P0 planned | T-004,T-006,T-011 | REQ-009 | FileEntry identity, backend capability, links/duplicates, safe file ops and conflicts; AC-009 |
| T-014 | E3 | P1 planned | T-012,T-013 | REQ-009 | DnD/file promises, batch rename/copy/move/delete, send Core; AC-009 |
| T-015 | E3 | P1 planned | T-012,T-013 | REQ-010 | Native media, bounded range, Quick Look, metadata, resource leases; AC-010 |
| T-016 | E3 | P1 planned | T-015 | REQ-008,REQ-010 | Persistent cache TTL/limits, cancellation, large-list benchmark; AC-008,AC-010 |
| T-017 | E4 | P0 planned | T-007,T-008,T-011,T-014,T-016 | REQ-001,REQ-003,REQ-005,REQ-007,REQ-009,REQ-011 | Security/fault scenarios, stale identity/destructive risk and actual failure injection; AC-001,AC-003,AC-005,AC-007,AC-009,AC-011 |
| T-018 | E4 | P0 planned | T-005,T-006,T-017 | REQ-001,REQ-002,REQ-007,REQ-009,REQ-010 | Test disposable endpoints; measured backend/version support and conditional traffic optimization; AC-001,AC-002,AC-007,AC-009,AC-010 |
| T-019 | E1 | P1 planned | T-002,T-003,T-021 | REQ-004,REQ-011 | Profile/Workspace CRUD через GUI/CLI/TUI, общие настройки и видимость, редакторы оформления, документированные исключения, export/import, remap и restore с сохранением блоков; AC-004,AC-011,AC-013 |
| T-020 | E4 | P0 planned | T-010,T-014,T-016,T-018,T-019,T-022 | REQ-012,REQ-013 | Регрессия всех AC, сборка GUI/CLI/TUI одной версии, smoke, пользовательские инструкции, миграция и откат; AC-012,AC-013 |
| T-021 | E0 | P0 planned | T-001 | REQ-012,REQ-013 | Общий вход прикладных операций и точки входа CLI/TUI; один безопасный сценарий через все интерфейсы на fake adapter. Зафиксировать грамматику, версионируемый вывод, TUI-ввод и механизм межпроцессного владения; AC-012,AC-013 |
| T-022 | E4 | P0 planned | T-010,T-014,T-016,T-018,T-019,T-021 | REQ-013 | Свести evidence E1–E3, проверить матрицу паритета, совместный доступ к состоянию и профилям, изоляцию оформления, CLI без TTY и TUI в псевдотерминале. Все обязательные строки матрицы подтверждены до выпуска; AC-013 |

Для T-004–T-016 и T-019 пользовательские результаты закрываются в том же этапе для GUI, CLI и TUI. В декомпозиции связать общий контракт, три точки входа и evidence по AC-013 с ID задачи. Инфраструктурные изменения проверяются через связанные операции.

Ordering E1 T-019 after T-003 (ID assigned later; no circular dependency). Dependency graph determines execution. Future tasks not decomposed until separate design; E5–E7 in [Roadmap](roadmap.md).

## Реализованные части GUI

[x] означает статическое подтверждение по исходникам.

- [x] T-001.01 (E0, REQ-001, AC-001) — Выбор папки назначения на Mac с переключением на Copy. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift)
- [x] T-001.02 (E0, REQ-012, AC-012) — Настраиваемая панель инструментов и Touch Bar с общими действиями Dashboard. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift), [RelayCommand.swift](../../../Sources/RcloneMac/RelayCommand.swift), [App.swift](../../../Sources/RcloneMac/App.swift)
- [x] T-004.01 (E1, REQ-001, AC-001) — Локальный запуск rclone и SSH-запуск с одного выбранного исполнителя. [Engine.swift](../../../Sources/RcloneMac/Engine.swift), [ExplorerIO.swift](../../../Sources/RcloneMac/ExplorerIO.swift)
- [x] T-006.01 (E2, REQ-002, AC-002) — Выбор бинарника и чтение списка remotes через listremotes. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-007.01 (E2, REQ-003, AC-003) — Copy/Sync/Move, Dry run и подтверждение Sync/Move при прямом запуске. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-007.02 (E2, REQ-003, AC-003) — Фиксированные переключатели и числовые параметры rclone, ручной ввод и Stable Drive. [ArgumentEditor.swift](../../../Sources/RcloneMac/ArgumentEditor.swift), [TransferOptions.swift](../../../Sources/RcloneMac/TransferOptions.swift)
- [x] T-007.03 (E2, REQ-003, AC-003) — Визуальные исключения для выбранного источника и сборка аргументов для Start и Queue. [ArgumentEditor.swift](../../../Sources/RcloneMac/ArgumentEditor.swift), [SourceExclusionBrowser.swift](../../../Sources/RcloneMac/SourceExclusionBrowser.swift), [TransferOptions.swift](../../../Sources/RcloneMac/TransferOptions.swift), [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-008.01 (E2, REQ-005, AC-005) — Последовательная очередь в памяти: enqueue, next и запуск следующего задания после успешного завершения. [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-008.02 (E2, REQ-005, AC-005) — Локальная пауза и возобновление, запрос остановки локальной или SSH-передачи. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-010.01 (E2, REQ-006, AC-006) — Опрос RC для активной задачи и лог процесса. [Engine.swift](../../../Sources/RcloneMac/Engine.swift)
- [x] T-012.01 (E3, REQ-008, AC-008) — Навигация и выбор в одной панели Explorer. [ExplorerState.swift](../../../Sources/RcloneMac/ExplorerState.swift)
- [x] T-012.02 (E3, REQ-008, AC-008) — Список и плитки, фильтрация по имени и сортировка. [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift)
- [x] T-013.01 (E3, REQ-009, AC-009) — Создание папки, переименование и удаление через Explorer. [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift)
- [x] T-014.01 (E3, REQ-009, AC-009) — Загрузка файлов на Mac, отправка файлов и drag-and-drop с Finder. [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift), [ExplorerIO.swift](../../../Sources/RcloneMac/ExplorerIO.swift), [ExplorerDrag.swift](../../../Sources/RcloneMac/ExplorerDrag.swift)
- [x] T-014.02 (E3, REQ-009, AC-009) — Copy/Cut/Paste в рамках подключения Explorer. [ExplorerState.swift](../../../Sources/RcloneMac/ExplorerState.swift), [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift)
- [x] T-015.01 (E3, REQ-010, AC-010) — Quick Look и миниатюры с кэшем в памяти. [ExplorerState.swift](../../../Sources/RcloneMac/ExplorerState.swift), [ExplorerMedia.swift](../../../Sources/RcloneMac/ExplorerMedia.swift), [CloudBrowser.swift](../../../Sources/RcloneMac/CloudBrowser.swift)
- [x] T-019.01 (E1, REQ-004, AC-004) — Локальные настройки оформления GUI через AppStorage. [Dashboard.swift](../../../Sources/RcloneMac/Dashboard.swift), [RelayAppearance.swift](../../../Sources/RcloneMac/RelayAppearance.swift)
