---
title: "E2 — Core"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/README.md"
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
| T-005.01 | Проверить обнаружение бинарников и версионный probe на Mac и VPS | P1 | planned | T-004 | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | — |
| T-005.02 | Установить две версии рядом и проверить переключение с сохранением текущих конфигов | P1 | planned | T-005.01 | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | — |
| T-005.03 | Воспроизвести неудачное обновление и проверить откат к рабочей версии | P1 | planned | T-005.02 | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | — |
| T-006 | config/remotes CRUD/auth/backup/restore, lock | P0 | planned | T-003,T-005 | [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-002, AC-011](../../../docs/40-development/testing.md) | — |
| T-006.01 | Выбор бинарника и чтение списка remotes через listremotes | P1 | implemented-static | — | [REQ-002](../../../docs/20-features/rclone-manager/README.md) | [AC-002](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-006.02 | Разделить read-only внешний config и управляемый config с блокировкой и backup перед записью | P0 | planned | T-003,T-005 | [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-002, AC-011](../../../docs/40-development/testing.md) | — |
| T-006.03 | Проверить CRUD, переподключение и восстановление remotes на одноразовом config | P0 | planned | T-006.02 | [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-002, AC-011](../../../docs/40-development/testing.md) | — |
| T-007 | Basic/Advanced/Expert, dynamic flags, compiler/consent/dry-run | P0 | planned | T-005,T-006 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | — |
| T-007.01 | Copy/Sync/Move, Dry run и подтверждение Sync/Move при прямом запуске | P0 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-007.02 | Фиксированные переключатели и числовые параметры rclone, ручной ввод и Stable Drive | P1 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [ArgumentEditor.swift](../../../../Sources/RcloneMac/ArgumentEditor.swift), [TransferOptions.swift](../../../../Sources/RcloneMac/TransferOptions.swift) |
| T-007.03 | Визуальные исключения для выбранного источника и сборка аргументов для Start и Queue | P1 | implemented-static | — | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [ArgumentEditor.swift](../../../../Sources/RcloneMac/ArgumentEditor.swift), [SourceExclusionBrowser.swift](../../../../Sources/RcloneMac/SourceExclusionBrowser.swift), [TransferOptions.swift](../../../../Sources/RcloneMac/TransferOptions.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-007.04 | Проверить на локальных данных аргументы rclone, вложенные исключения и имена со спецсимволами | P0 | verified | T-007.02,T-007.03 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | [TransferOptions.swift](../../../../Sources/RcloneMac/TransferOptions.swift), [SourceExclusionBrowser.swift](../../../../Sources/RcloneMac/SourceExclusionBrowser.swift), [Проверка](../../context/verification.md#сверка-реализации-skls-на-fbc1ed2) |
| T-007.05 | Прогнать в текущем GUI выбор вложенного файла и папки, смену источника и dry-run с визуальными исключениями | P0 | planned | T-007.03 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | — |
| T-007.06 | Подключить каталог операций и флагов к capabilities выбранной версии, затем проверить Basic, Advanced и Expert | P0 | planned | T-005,T-006 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | — |
| T-007.07 | Привязать согласие к конкретному плану и проверить dry-run и отказ при устаревшем согласии в трёх интерфейсах | P0 | planned | T-007.06 | [REQ-003](../../../docs/20-features/commands/README.md) | [AC-003](../../../docs/40-development/testing.md) | — |
| T-008 | Job durable state/attempts and recovery, controls, scheduler locks | P0 | planned | T-002,T-004,T-007 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-008.01 | Последовательная очередь в памяти: enqueue, next и запуск следующего задания после успешного завершения | P0 | implemented-static | — | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-008.02 | Локальная пауза и возобновление, запрос остановки локальной или SSH-передачи | P1 | implemented-static | — | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-008.03 | Сохранять intent, snapshot задания и номер попытки до запуска процесса | P0 | planned | T-002,T-004,T-007 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-008.04 | Восстанавливать очередь после перезапуска и блокировать повтор при unknownOutcome или конфликте владения | P0 | planned | T-008.03 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-008.05 | Проверить переходы и доступность Start, Pause, Stop и Retry для Local и SSH | P0 | planned | T-008.04 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-009 | DAG dependencies, priority/parallelism/retry gates and UI | P1 | planned | T-008 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-009.01 | Реализовать граф зависимостей и показать причину блокировки при неуспешном предшественнике | P1 | planned | T-008 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-009.02 | Проверить приоритет, лимит параллелизма и допустимость retry на общей очереди | P1 | planned | T-009.01 | [REQ-005](../../../docs/20-features/tasks/README.md) | [AC-005](../../../docs/40-development/testing.md) | — |
| T-010 | RC/streams, per-job telemetry/history/logs, bounded UI | P1 | planned | T-003,T-008 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | — |
| T-010.01 | Опрос RC для активной задачи и лог процесса | P1 | implemented-static | — | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-010.02 | Показать в Transfer Overview байты, скорость, ETA, ошибки и прогресс активных файлов | P1 | implemented-static | T-010.01 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-010.03 | Изменять лимит скорости активной передачи через RC | P1 | implemented-static | T-010.01 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../../../Sources/RcloneMac/Engine.swift) |
| T-010.04 | Связать события, прогресс и логи со стабильным ID задачи и попытки | P1 | planned | T-003,T-008 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | — |
| T-010.05 | Проверить историю, ограничения отображения и одинаковый итог при недоступном RC во всех интерфейсах | P1 | planned | T-010.04 | [REQ-006](../../../docs/20-features/tasks/README.md) | [AC-006](../../../docs/40-development/testing.md) | — |
| T-011 | Plan graph + preview and staged transfer, partial/cleanup | P0 | planned | T-006,T-007,T-009,T-010 | [REQ-007](../../../docs/20-features/routing/README.md) | [AC-007](../../../docs/40-development/testing.md) | — |
| T-011.01 | Сформировать предпросмотр маршрута с исполнителем, шагами, назначениями и оценкой трафика | P0 | planned | T-006,T-007,T-009,T-010 | [REQ-007](../../../docs/20-features/routing/README.md) | [AC-007](../../../docs/40-development/testing.md) | — |
| T-011.02 | Проверить передачу через staging на два назначения, частичный исход и безопасную очистку | P0 | planned | T-011.01 | [REQ-007](../../../docs/20-features/routing/README.md) | [AC-007](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
