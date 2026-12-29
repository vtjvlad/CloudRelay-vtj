---
title: "E0 — Baseline"
status: review
mvp: true
source: "../../../.dep/.blueprint/80-roadmap/roadmap.md"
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
| T-021 | Общий вход прикладных операций и точки входа CLI/TUI; один безопасный сценарий через все интерфейсы на fake adapter. Зафиксировать грамматику, версионируемый вывод, TUI-ввод и механизм межпроцессного владения | P0 | planned | T-001 | [REQ-012](../../../docs/15-build-system/README.md), [REQ-013](../../../docs/50-terminal/shared-contract.md) | [AC-012, AC-013](../../../docs/40-development/testing.md) | — |

Проверки этапа фиксируются в [журнале](../../context/verification.md). Атомарные строки с кодовым доказательством отражают существующую часть родительской задачи.
