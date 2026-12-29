---
title: "E1 — Foundation"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/roadmap.md"
---

# E1 — Foundation

JSON, Keychain, транспорты, общие профили с оформлением по интерфейсам и диагностика.

Состояние этапа — запланирован.

## Зависимости и критерий выхода

T-002–T-004,T-019; AC-001,AC-004,AC-011 и строки матрицы AC-013 для этапа.

Межэтапные зависимости задач • [E0](E0-baseline.md).

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-002 | Шесть общих Codable-профилей, refs и функциональные ревизии, привязанные блоки интерфейсов, атомарное хранение, миграции и backup | P0 | planned | T-001 | [REQ-004](../../../docs/20-features/profiles/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-004, AC-011](../../../docs/40-development/testing.md) | — |
| T-003 | Keychain references, export redaction, file permissions, sanitized logs and backup | P0 | planned | T-002 | [REQ-004](../../../docs/20-features/profiles/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-011](../../../docs/40-development/testing.md) | — |
| T-004 | Local/SSH Transport, независимые узлы, profiles/diagnostics и typed outcomes через GUI/CLI/TUI | P0 | planned | T-001,T-003,T-021 | [REQ-001](../../../docs/20-features/execution/README.md) | [AC-001, AC-013](../../../docs/40-development/testing.md) | — |
| T-004.01 | Локальный запуск rclone и SSH-запуск с одного выбранного исполнителя | P0 | implemented-static | — | [REQ-001](../../../docs/20-features/execution/README.md) | [AC-001](../../../docs/40-development/testing.md) | [Engine.swift](../../../../Sources/RcloneMac/Engine.swift), [ExplorerIO.swift](../../../../Sources/RcloneMac/ExplorerIO.swift) |
| T-019 | Profile/Workspace CRUD через GUI/CLI/TUI, общие настройки и видимость, редакторы оформления, документированные исключения, export/import, remap и restore с сохранением блоков | P1 | planned | T-002,T-003,T-021 | [REQ-004](../../../docs/20-features/profiles/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-004, AC-011, AC-013](../../../docs/40-development/testing.md) | — |
| T-019.01 | Локальные настройки оформления GUI через AppStorage | P1 | implemented-static | — | [REQ-004](../../../docs/20-features/profiles/README.md) | [AC-004](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [RelayAppearance.swift](../../../../Sources/RcloneMac/RelayAppearance.swift) |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
