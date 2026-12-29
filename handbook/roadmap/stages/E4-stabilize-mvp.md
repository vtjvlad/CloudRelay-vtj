---
title: "E4 — Stabilize MVP"
status: review
mvp: true
source: "../../../.dep/.blueprint/80-roadmap/README.md"
---

# E4 — Stabilize MVP

Безопасность, тестовые endpoints, полная регрессия паритета, миграция и выпуск.

Состояние этапа — запланирован.

## Зависимости и критерий выхода

T-017,T-018,T-022,T-020; AC-001–013, сборка и smoke всех артефактов на macOS.

Межэтапные зависимости задач • [E0](E0-baseline.md), [E1](E1-foundation.md), [E2](E2-core.md), [E3](E3-explorer.md).

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-017 | Security/fault scenarios, stale identity/destructive risk and actual failure injection | P0 | planned | T-007,T-008,T-011,T-014,T-016 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-003](../../../docs/20-features/commands/README.md), [REQ-005](../../../docs/20-features/tasks/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-001, AC-003, AC-005, AC-007, AC-009, AC-011](../../../docs/40-development/testing.md) | — |
| T-017.01 | Воспроизвести разрыв SSH до запуска и после возможного запуска с проверкой исхода и запрета опасного повтора | P0 | planned | T-007,T-008,T-011,T-014,T-016 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-003](../../../docs/20-features/commands/README.md), [REQ-005](../../../docs/20-features/tasks/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-001, AC-003, AC-005, AC-007, AC-009, AC-011](../../../docs/40-development/testing.md) | — |
| T-017.02 | Прогнать устаревший consent, stale identity, опасную команду и проверки на утечки чувствительных данных | P0 | planned | T-017.01 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-003](../../../docs/20-features/commands/README.md), [REQ-005](../../../docs/20-features/tasks/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-011](../../../docs/20-features/profiles/README.md) | [AC-001, AC-003, AC-005, AC-007, AC-009, AC-011](../../../docs/40-development/testing.md) | — |
| T-018 | Test disposable endpoints; measured backend/version support and conditional traffic optimization | P0 | planned | T-005,T-006,T-017 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-010](../../../docs/20-features/media/README.md) | [AC-001, AC-002, AC-007, AC-009, AC-010](../../../docs/40-development/testing.md) | — |
| T-018.01 | Подготовить одноразовые Local, SSH и облачные endpoints и измерить capabilities выбранных версий | P0 | planned | T-005,T-006,T-017 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-010](../../../docs/20-features/media/README.md) | [AC-001, AC-002, AC-007, AC-009, AC-010](../../../docs/40-development/testing.md) | — |
| T-018.02 | Записать результаты стандартных передач, ссылок и range read с условиями server-side copy и fallback | P0 | planned | T-018.01,T-014.06 | [REQ-001](../../../docs/20-features/execution/README.md), [REQ-002](../../../docs/20-features/rclone-manager/README.md), [REQ-007](../../../docs/20-features/routing/README.md), [REQ-009](../../../docs/20-features/explorer/README.md), [REQ-010](../../../docs/20-features/media/README.md) | [AC-001, AC-002, AC-007, AC-009, AC-010](../../../docs/40-development/testing.md) | — |
| T-020 | Регрессия всех AC, сборка GUI/CLI/TUI одной версии, smoke, пользовательские инструкции, миграция и откат | P0 | planned | T-010,T-014,T-016,T-018,T-019,T-022 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-020.01 | Воспроизвести сборку и запуск GUI, CLI и TUI одной версии на целевой macOS | P0 | planned | T-010,T-014,T-016,T-018,T-019,T-022 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-020.02 | Проверить миграцию и откат, сверить инструкции с подтверждёнными функциями и закрыть регрессию AC | P0 | planned | T-020.01 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-022 | Свести evidence E1–E3, проверить матрицу паритета, совместный доступ к состоянию и профилям, изоляцию оформления, CLI без TTY и TUI в псевдотерминале. Все обязательные строки матрицы подтверждены до выпуска | P0 | planned | T-010,T-014,T-016,T-018,T-019,T-021 | [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-013](../../../docs/40-development/testing.md) | — |
| T-022.01 | Заполнить AC-013 результатами E1–E3 и прогнать общий набор fixtures в GUI, CLI без TTY и TUI в PTY | P0 | planned | T-010,T-014,T-016,T-018,T-019,T-021 | [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-013](../../../docs/40-development/testing.md) | — |
| T-022.02 | Проверить общий профиль, конкурентную запись, единственный запуск и отдельное оформление интерфейсов | P0 | planned | T-022.01 | [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-013](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
