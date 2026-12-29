---
title: "E0 — Baseline"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/README.md"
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
| T-001.03 | Собрать текущий SwiftPM GUI на macOS | P0 | verified | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Package.swift](../../../../Package.swift), [Проверка](../../context/verification.md#сверка-реализации-skls-на-fbc1ed2) |
| T-001.04 | Добавить Logs через Customize Toolbar и открыть журнал новой кнопкой | P0 | verified | T-001.02 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Проверка](../../context/verification.md#сверка-реализации-skls-на-fbc1ed2) |
| T-001.05 | Прогнать в текущем GUI выбор Mac folder, отмену диалога и локальный Copy с наблюдением Transfer Overview | P0 | verified | T-001.03 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [GUI Copy, отмена, Transfer Overview](../../context/verification.md#проверка-t-001-05) |
| T-001.06 | Зафиксировать штатные точки входа и выделить Domain, протокол адаптера и тестовый fake | P0 | planned | T-001.03 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | — |
| T-001.07 | Проверить изолированный read-only сценарий на fake adapter через GUI | P0 | planned | T-001.06 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | — |
| T-021 | Общий вход прикладных операций и точки входа CLI/TUI; один безопасный сценарий через все интерфейсы на fake adapter. Зафиксировать грамматику, версионируемый вывод, TUI-ввод и механизм межпроцессного владения | P0 | planned | T-001 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-021.01 | Описать команды, схему версионируемого вывода и коды завершения CLI, клавиатурный ввод и раскладку TUI | P0 | planned | T-001.06 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-021.02 | Определить, какой процесс владеет исполнением и записью, включая случаи закрытого GUI и конфликтов записи | P0 | planned | T-021.01 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |
| T-021.03 | Подключить точки входа CLI и TUI к одному прикладному запросу и прогнать общий read-only сценарий через три интерфейса | P0 | planned | T-021.02,T-001.07 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.

## Дымовая проверка Transfer на skls

**T-001.05 проверена 29.12.2026**: выбор Mac folder записал путь и оставил Copy; отмена сохранила прежнее назначение и Copy; реальный локальный Copy завершился, а Transfer Overview показал полный объём и прогресс файлов. [Результат и границы прогона](../../context/verification.md#проверка-t-001-05).

T-001 остаётся открытой: недоступность редактора во время передачи, Dry run и ожидаемый исполнитель для других маршрутов в этом прогоне не проверялись. При заполненном SSH host выбранный путь всё ещё будет интерпретироваться rclone на VPS; см. [DRIFT-015](../../context/drift.md#выбор-папки-назначения-и-ssh).

Сборка `swift build` на macOS прошла на ревизии `c354b97`. Остальные критерии T-001 и критерий выхода E0 открыты. [Журнал проверок](../../context/verification.md).
