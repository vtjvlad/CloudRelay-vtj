---
title: S01 — MVP core
status: draft
mvp: true
source: .dep/.blueprint/80-roadmap, docs/20-features/mvp-scope.md
---

# S01 — MVP core

| Поле | Значение |
|------|----------|
| **ID** | S01 |
| **Статус** | `завершено` |
| **dependsOn** | — |
| **Версия** | `0.0.1` (не повышать) |

## Цель / границы

**Входит:** один JS-файл (ESM/CJS); basic + imports/exports + graph; минимальный CLI + JSON; каркас core + контракт инспектора.

**Не входит:** всё из [deferred](../../../docs/20-features/deferred/README.md) (TUI, modifications, validation D, quality, viz, multi-lang, monorepo, `--level`).

## Зависимости

Нет предыдущих этапов. Блокирует S02+.

## Источники

- [`docs/20-features/mvp-scope.md`](../../../docs/20-features/mvp-scope.md)
- [`docs/50-cli/interface.md`](../../../docs/50-cli/interface.md)
- [`docs/20-architecture/`](../../../docs/20-architecture/overview.md)
- Детальный backlog: [`../mvp-backlog.md`](../mvp-backlog.md)

## Подэтапы

| ID | Название | Статус | Задачи |
|----|----------|--------|--------|
| S01-A | Спека | `завершено` | MVP-001 |
| S01-B | Каркас + ADR парсера | `завершено` | MVP-002, MVP-003, MVP-004 |
| S01-C | Инспекторы + reporters + CLI | `завершено` | MVP-005…010 |
| S01-D | Стабилизация | `завершено` | MVP-011 |

## Задачи

История MVP собрана в [backlog](../mvp-backlog.md).

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| MVP-001 | Утвердить рабочую спеку `docs/` + `handbook/` | высокий | verified | — | [inspector-contract](../../../docs/20-architecture/inspector-contract.md) | [REQ-001](../traceability.md#req-001) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-002 | Каркас `src/`: cli, core, регистрация инспекторов | высокий | verified | MVP-001 | [inspector-contract](../../../docs/20-architecture/inspector-contract.md) | [REQ-001](../traceability.md#req-001) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-003 | ADR: выбор JS AST-парсера | высокий | verified | MVP-001 | [inspector-contract](../../../docs/20-architecture/inspector-contract.md) | [REQ-001](../traceability.md#req-001) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-004 | Модуль `parsers` + загрузка SourceFile | высокий | verified | MVP-002, MVP-003 | [inspector-contract](../../../docs/20-architecture/inspector-contract.md) | [REQ-001](../traceability.md#req-001) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-005 | Инспектор basic-file-information | высокий | verified | MVP-002 | [basic-file-information](../../../docs/20-features/analysis/basic-file-information.md) | [REQ-002](../traceability.md#req-002) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-006 | Инспектор import-export-analysis | высокий | verified | MVP-004 | [import-export-analysis](../../../docs/20-features/analysis/import-export-analysis.md) | [REQ-003](../traceability.md#req-003) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-007 | Инспектор dependency-analysis | высокий | verified | MVP-006 | [dependency-analysis](../../../docs/20-features/analysis/dependency-analysis.md) | [REQ-004](../traceability.md#req-004) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-008 | Reporters text + json (все MVP-секции) | высокий | verified | MVP-005, MVP-006, MVP-007 | [interface](../../../docs/50-cli/interface.md) | [REQ-005](../traceability.md#req-005) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-009 | CLI флаги MVP + pipeline + коды выхода | высокий | verified | MVP-005, MVP-006, MVP-007, MVP-008 | [interface](../../../docs/50-cli/interface.md) | [REQ-005](../traceability.md#req-005) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-010 | Фикстуры и тесты AC | высокий | verified | MVP-009 | [interface](../../../docs/50-cli/interface.md) | [REQ-005](../traceability.md#req-005) | [Исторический TODO](../todo-checklist.md#s01) |
| MVP-011 | Обновить handbook/context после стабилизации | средний | verified | MVP-010 | [interface](../../../docs/50-cli/interface.md) | [REQ-005](../traceability.md#req-005) | [Исторический TODO](../todo-checklist.md#s01) |

## Чеклист этапа

- [x] S01-A: ключевые docs в `review`/`accepted` (MVP-001)
- [x] S01-B: каркас `src/`, ADR парсера, parsers (MVP-002…004)
- [x] S01-C: три инспектора, reporters, CLI pipeline (MVP-005…009)
- [x] S01-C: фикстуры и тесты AC (MVP-010)
- [x] S01-D: context обновлён (MVP-011)
- [x] Exit criteria выполнены, approve владельца на переход к S02

## Exit criteria

1. CLI анализирует один JS-файл: `--basic`, `--imports`, `--exports`, `--graph`, `--json`.
2. Реализация не тянет deferred-фичи.
3. AC из MVP-доков закрыты тестами на фикстурах.
4. Владелец подтвердил закрытие S01.
