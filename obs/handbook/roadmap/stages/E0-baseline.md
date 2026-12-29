---
title: "E0 — Baseline"
status: review
mvp: true
source: "../../../blueprint/80-roadmap/README.md"
---

# E0 — Baseline

Сборка и регрессии текущего приложения, границы общего ядра, точки входа GUI/CLI/TUI.

Состояние этапа — завершён по реализации.

## Зависимости и критерий выхода

T-001 и T-021 реализованы. В E0 утверждён выход по реализации без дополнительных тестов.

## Задачи этапа

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| T-001 | Зафиксировать базовую сборку и выделить Domain и адаптер списка подключений | P0 | implemented-static | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [SwiftPM](../../../../Package.swift) |
| T-001.01 | Выбор папки назначения на Mac с переключением на Copy | P0 | implemented-static | — | [REQ-001](../../../docs/20-features/execution/README.md) | [AC-001](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift) |
| T-001.02 | Настраиваемая панель инструментов и Touch Bar с общими действиями Dashboard | P1 | implemented-static | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [RelayCommand.swift](../../../../Sources/RcloneMac/RelayCommand.swift), [App.swift](../../../../Sources/RcloneMac/App.swift) |
| T-001.03 | Собрать текущий SwiftPM GUI на macOS | P0 | verified | — | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Package.swift](../../../../Package.swift), [Проверка](../../context/verification.md#сверка-реализации-skls-на-fbc1ed2) |
| T-001.04 | Добавить Logs через Customize Toolbar и открыть журнал новой кнопкой | P0 | verified | T-001.02 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Dashboard.swift](../../../../Sources/RcloneMac/Dashboard.swift), [Проверка](../../context/verification.md#сверка-реализации-skls-на-fbc1ed2) |
| T-001.05 | Прогнать в текущем GUI выбор Mac folder, отмену диалога и локальный Copy с наблюдением Transfer Overview | P0 | verified | T-001.03 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [GUI Copy, отмена, Transfer Overview](../../context/verification.md#проверка-t-001-05) |
| T-001.06 | Выделить Domain, протокол адаптера и демонстрационный каталог | P0 | implemented-static | T-001.03 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [RemoteCatalog](../../../../Sources/CloudRelayDomain/RemoteCatalog.swift) |
| T-001.07 | Проверка сценария GUI на демонстрационном каталоге (пропущена по запросу владельца) | P0 | deferred | T-001.06 | [REQ-012](../../../docs/15-build-system/README.md) | [AC-012](../../../docs/40-development/testing.md) | [Решение по проверкам](../../context/verification.md#закрытие-e0) |
| T-021 | Общий запрос списка подключений через GUI, CLI и TUI и контракт терминальных интерфейсов | P0 | implemented-static | T-001 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | [Общий контракт](../../../docs/50-terminal/shared-contract.md#реализация-e0) |
| T-021.01 | Описать команду списка подключений, JSON, коды выхода и клавиши TUI | P0 | implemented-static | T-001.06 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | [CLI](../../../docs/50-terminal/cli.md#команда-e0), [TUI](../../../docs/50-terminal/tui.md#экран-e0) |
| T-021.02 | Описать владельца исполнения и записи при закрытом GUI и конфликте записи | P0 | implemented-static | T-021.01 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | [Владение](../../../docs/50-terminal/shared-contract.md#владение-процессом-и-записью) |
| T-021.03 | Подключить GUI, CLI и TUI к общему запросу списка подключений | P0 | implemented-static | T-021.02,T-001.06 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | [EntryPoint](../../../../Sources/RcloneMac/EntryPoint.swift), [GUI](../../../../Sources/RcloneMac/Engine.swift) |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.

## Дымовая проверка Transfer на skls

**T-001.05 проверена 29.12.2026**: выбор Mac folder записал путь и оставил Copy; отмена сохранила прежнее назначение и Copy; реальный локальный Copy завершился, а Transfer Overview показал полный объём и прогресс файлов. [Результат и границы прогона](../../context/verification.md#проверка-t-001-05).


[Границы закрытия этапа](../../context/verification.md#закрытие-e0).
