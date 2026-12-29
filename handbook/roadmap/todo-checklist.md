---
title: "Чек-лист задач"
status: review
mvp: true
source: "../../.dep/.blueprint/80-roadmap/README.md"
---

# Чек-лист задач

Статус реализации отражён по [таблицам этапов](stages/README.md). Отметки статического подтверждения относятся к указанному механизму.

## E0 — Baseline

- [ ] T-001: Зафиксировать build/smoke исходного app, вынести Domain и interfaces, fake adapter, tests
- [x] T-001.01: Выбор папки назначения на Mac с переключением на Copy. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-001.02: Настраиваемая панель инструментов и Touch Bar с общими действиями Dashboard. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-021: Общий вход прикладных операций и точки входа CLI/TUI; один безопасный сценарий через все интерфейсы на fake adapter. Зафиксировать грамматику, версионируемый вывод, TUI-ввод и механизм межпроцессного владения
- [ ] Критерий выхода E0 — T-001,T-021; smoke общего сценария на fake adapter через три интерфейса, проект терминального контракта.

## E1 — Foundation

- [ ] T-002: Шесть общих Codable-профилей, refs и функциональные ревизии, привязанные блоки интерфейсов, атомарное хранение, миграции и backup
- [ ] T-003: Keychain references, export redaction, file permissions, sanitized logs and backup
- [ ] T-004: Local/SSH Transport, независимые узлы, profiles/diagnostics и typed outcomes через GUI/CLI/TUI
- [x] T-004.01: Локальный запуск rclone и SSH-запуск с одного выбранного исполнителя. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-019: Profile/Workspace CRUD через GUI/CLI/TUI, общие настройки и видимость, редакторы оформления, документированные исключения, export/import, remap и restore с сохранением блоков
- [x] T-019.01: Локальные настройки оформления GUI через AppStorage. Подтверждено чтением исходников. Приёмка открыта.
- [ ] Критерий выхода E1 — T-002–T-004,T-019; AC-001,AC-004,AC-011 и строки матрицы AC-013 для этапа.

## E2 — Core

- [ ] T-005: discover/install/probe side-by-side versions Mac/VPS, verified update/rollback
- [ ] T-006: config/remotes CRUD/auth/backup/restore, lock
- [x] T-006.01: Выбор бинарника и чтение списка remotes через listremotes. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-007: Basic/Advanced/Expert, dynamic flags, compiler/consent/dry-run
- [x] T-007.01: Copy/Sync/Move, Dry run и подтверждение Sync/Move при прямом запуске. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-007.02: Фиксированные переключатели и числовые параметры rclone, ручной ввод и Stable Drive. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-007.03: Визуальные исключения для выбранного источника и сборка аргументов для Start и Queue. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-008: Job durable state/attempts and recovery, controls, scheduler locks
- [x] T-008.01: Последовательная очередь в памяти: enqueue, next и запуск следующего задания после успешного завершения. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-008.02: Локальная пауза и возобновление, запрос остановки локальной или SSH-передачи. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-009: DAG dependencies, priority/parallelism/retry gates and UI
- [ ] T-010: RC/streams, per-job telemetry/history/logs, bounded UI
- [x] T-010.01: Опрос RC для активной задачи и лог процесса. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-011: Plan graph + preview and staged transfer, partial/cleanup
- [ ] Критерий выхода E2 — T-005–T-011; AC-002,AC-003,AC-005–007 на fake/local, SSH smoke и строки матрицы AC-013 для этапа.

## E3 — Explorer

- [ ] T-012: Workspace independent panes/tabs/views, bookmarks, search, cache invalidation
- [x] T-012.01: Навигация и выбор в одной панели Explorer. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-012.02: Список и плитки, фильтрация по имени и сортировка. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-013: FileEntry identity, backend capability, links/duplicates, safe file ops and conflicts
- [x] T-013.01: Создание папки, переименование и удаление через Explorer. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-014: DnD/file promises, batch rename/copy/move/delete, send Core
- [x] T-014.01: Загрузка файлов на Mac, отправка файлов и drag-and-drop с Finder. Подтверждено чтением исходников. Приёмка открыта.
- [x] T-014.02: Copy/Cut/Paste в рамках подключения Explorer. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-015: Native media, bounded range, Quick Look, metadata, resource leases
- [x] T-015.01: Quick Look и миниатюры с кэшем в памяти. Подтверждено чтением исходников. Приёмка открыта.
- [ ] T-016: Persistent cache TTL/limits, cancellation, large-list benchmark
- [ ] Критерий выхода E3 — T-012–T-016; AC-008–010, интеграция с Core и строки матрицы AC-013 для этапа.

## E4 — Stabilize MVP

- [ ] T-017: Security/fault scenarios, stale identity/destructive risk and actual failure injection
- [ ] T-018: Test disposable endpoints; measured backend/version support and conditional traffic optimization
- [ ] T-020: Регрессия всех AC, сборка GUI/CLI/TUI одной версии, smoke, пользовательские инструкции, миграция и откат
- [ ] T-022: Свести evidence E1–E3, проверить матрицу паритета, совместный доступ к состоянию и профилям, изоляцию оформления, CLI без TTY и TUI в псевдотерминале. Все обязательные строки матрицы подтверждены до выпуска
- [ ] Критерий выхода E4 — T-017,T-018,T-022,T-020; AC-001–013, сборка и smoke всех артефактов на macOS.

Пользовательский результат T-004–T-016 и T-019 закрывается в пределах одного
этапа для GUI, CLI и TUI. При декомпозиции связывайте общий контракт, три точки
входа и доказательство AC-013 с ID задачи. Инфраструктуру проверяйте через
зависимые операции. Порядок выполнения задаётся графом зависимостей. Подробная
декомпозиция E5–E7 появится после проектирования этих этапов.
