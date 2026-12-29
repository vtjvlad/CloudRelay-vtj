---
title: "E3 — Explorer"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/roadmap.md"
---

# E3 — Explorer

Навигация, ссылки, операции, медиа и кэш с терминальными сценариями.

Состояние этапа — запланирован.

## Зависимости и критерий выхода

T-012–T-016; AC-008–010, интеграция с Core и строки матрицы AC-013 для этапа.

Межэтапные зависимости задач • [E1](E1-foundation.md), [E2](E2-core.md).

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-012 | Workspace independent panes/tabs/views, bookmarks, search, cache invalidation | P1 | planned | T-002,T-004,T-011 | [REQ-008](../../../docs/20-features/explorer/README.md) | [AC-008](../../../docs/40-development/testing.md) | — |
| T-012.01 | Навигация и выбор в одной панели Explorer | P1 | implemented-static | — | [REQ-008](../../../docs/20-features/explorer/README.md) | [AC-008](../../../docs/40-development/testing.md) | [ExplorerState.swift](../../../../Sources/RcloneMac/ExplorerState.swift) |
| T-012.02 | Список и плитки, фильтрация по имени и сортировка | P1 | implemented-static | — | [REQ-008](../../../docs/20-features/explorer/README.md) | [AC-008](../../../docs/40-development/testing.md) | [CloudBrowser.swift](../../../../Sources/RcloneMac/CloudBrowser.swift) |
| T-013 | FileEntry identity, backend capability, links/duplicates, safe file ops and conflicts | P0 | planned | T-004,T-006,T-011 | [REQ-009](../../../docs/20-features/explorer/README.md) | [AC-009](../../../docs/40-development/testing.md) | — |
| T-013.01 | Создание папки, переименование и удаление через Explorer | P0 | implemented-static | — | [REQ-009](../../../docs/20-features/explorer/README.md) | [AC-009](../../../docs/40-development/testing.md) | [CloudBrowser.swift](../../../../Sources/RcloneMac/CloudBrowser.swift) |
| T-014 | DnD/file promises, batch rename/copy/move/delete, send Core | P1 | planned | T-012,T-013 | [REQ-009](../../../docs/20-features/explorer/README.md) | [AC-009](../../../docs/40-development/testing.md) | — |
| T-014.01 | Загрузка файлов на Mac, отправка файлов и drag-and-drop с Finder | P1 | implemented-static | — | [REQ-009](../../../docs/20-features/explorer/README.md) | [AC-009](../../../docs/40-development/testing.md) | [CloudBrowser.swift](../../../../Sources/RcloneMac/CloudBrowser.swift), [ExplorerIO.swift](../../../../Sources/RcloneMac/ExplorerIO.swift), [ExplorerDrag.swift](../../../../Sources/RcloneMac/ExplorerDrag.swift) |
| T-014.02 | Copy/Cut/Paste в рамках подключения Explorer | P1 | implemented-static | — | [REQ-009](../../../docs/20-features/explorer/README.md) | [AC-009](../../../docs/40-development/testing.md) | [ExplorerState.swift](../../../../Sources/RcloneMac/ExplorerState.swift), [CloudBrowser.swift](../../../../Sources/RcloneMac/CloudBrowser.swift) |
| T-015 | Native media, bounded range, Quick Look, metadata, resource leases | P1 | planned | T-012,T-013 | [REQ-010](../../../docs/20-features/media/README.md) | [AC-010](../../../docs/40-development/testing.md) | — |
| T-015.01 | Quick Look и миниатюры с кэшем в памяти | P1 | implemented-static | — | [REQ-010](../../../docs/20-features/media/README.md) | [AC-010](../../../docs/40-development/testing.md) | [ExplorerState.swift](../../../../Sources/RcloneMac/ExplorerState.swift), [ExplorerMedia.swift](../../../../Sources/RcloneMac/ExplorerMedia.swift), [CloudBrowser.swift](../../../../Sources/RcloneMac/CloudBrowser.swift) |
| T-016 | Persistent cache TTL/limits, cancellation, large-list benchmark | P1 | planned | T-015 | [REQ-008](../../../docs/20-features/explorer/README.md), [REQ-010](../../../docs/20-features/media/README.md) | [AC-008, AC-010](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
