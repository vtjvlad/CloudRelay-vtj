---
title: "E0 — Baseline"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/roadmap.md"
---

# E0 — Baseline

Сборка и регрессии текущего приложения, границы общего ядра, точки входа GUI/CLI/TUI.

Состояние этапа — активный, открыт.

## Зависимости и критерий выхода

T-001,T-021; smoke общего сценария на fake adapter через три интерфейса, проект терминального контракта.

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-001 | Зафиксировать build/smoke исходного app, вынести Domain и interfaces, fake adapter, tests | P0 | planned | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | — |
| T-001.01 | Выбор папки назначения на Mac с переключением на Copy | P0 | implemented-static | — | [REQ-001](../../../docs/20-features/execution/README.md) | [AC-001](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift) |
| T-001.02 | Настраиваемая панель инструментов и Touch Bar с общими действиями Dashboard | P1 | implemented-static | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [RelayCommand.swift](../../../../Sources/RcloneMac/RelayCommand.swift), [App.swift](../../../../Sources/RcloneMac/App.swift) |
| T-021 | Общий вход прикладных операций и точки входа CLI/TUI; один безопасный сценарий через все интерфейсы на fake adapter. Зафиксировать грамматику, версионируемый вывод, TUI-ввод и механизм межпроцессного владения | P0 | planned | T-001 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.

## Дымовая проверка Transfer на skls

В T-001 проверить сценарий локального исполнителя: выбор одной папки, установку Copy, сохранение параметров при отмене, недоступность редактора во время передачи и сухой прогон в тестовую папку. Результат отдельно записать в журнал проверок. Для заполненного SSH host зафиксировать ограничение [DRIFT-015](../../context/drift.md#выбор-папки-назначения-и-ssh).

Сборка `swift build` на macOS прошла на ревизии `c354b97`. Остальные критерии T-001 и критерий выхода E0 открыты. [Журнал проверок](../../context/verification.md).
