---
title: "E2 — Core"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/roadmap.md"
---

# E2 — Core

Rclone Manager, команды, очередь, мониторинг и маршруты во всех интерфейсах.

Состояние этапа — запланирован.

## Зависимости и критерий выхода

T-005–T-011; AC-002,AC-003,AC-005–007 на fake/local, SSH smoke и строки матрицы AC-013 для этапа.

Межэтапные зависимости задач • [E1](E1-foundation.md).

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-005 | discover/install/probe side-by-side versions Mac/VPS, verified update/rollback | P1 | planned | T-004 | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | — |
| T-006 | config/remotes CRUD/auth/backup/restore, lock | P0 | planned | T-003,T-005 | [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-002, AC-011](../../../docs/40-development/testing.md) | — |
| T-006.01 | Выбор бинарника и чтение списка remotes через listremotes | P1 | implemented-static | — | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-007 | Basic/Advanced/Expert, dynamic flags, compiler/consent/dry-run | P0 | planned | T-005,T-006 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | — |
| T-007.01 | Copy/Sync/Move, Dry run и подтверждение Sync/Move при прямом запуске | P0 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-007.02 | Фиксированные переключатели и числовые параметры rclone, ручной ввод и Stable Drive | P1 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [ArgumentEditor.swift](../../../../Sources/RcloneMac/ArgumentEditor.swift), [TransferOptions.swift](../../../../Sources/RcloneMac/TransferOptions.swift) |
| T-007.03 | Визуальные исключения для выбранного источника и сборка аргументов для Start и Queue | P1 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [ArgumentEditor.swift](../../../../Sources/RcloneMac/ArgumentEditor.swift), [SourceExclusionBrowser.swift](../../../../Sources/RcloneMac/SourceExclusionBrowser.swift), [TransferOptions.swift](../../../../Sources/RcloneMac/TransferOptions.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-008 | Job durable state/attempts and recovery, controls, scheduler locks | P0 | planned | T-002,T-004,T-007 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-008.01 | Последовательная очередь в памяти: enqueue, next и запуск следующего задания после успешного завершения | P0 | implemented-static | — | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-008.02 | Локальная пауза и возобновление, запрос остановки локальной или SSH-передачи | P1 | implemented-static | — | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-009 | DAG dependencies, priority/parallelism/retry gates and UI | P1 | planned | T-008 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-010 | RC/streams, per-job telemetry/history/logs, bounded UI | P1 | planned | T-003,T-008 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | — |
| T-010.01 | Опрос RC для активной задачи и лог процесса | P1 | implemented-static | — | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-011 | Plan graph + preview and staged transfer, partial/cleanup | P0 | planned | T-006,T-007,T-009,T-010 | [REQ-007](../../../docs/20-features/routing/README.md) | [AC-007](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
