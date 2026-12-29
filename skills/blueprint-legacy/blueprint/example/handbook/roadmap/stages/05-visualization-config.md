---
title: S05 — Visualization + config (E)
status: draft
mvp: false
source: .dep/.blueprint/20-features/visualization---E, 35-configurations, metadata---U
---

# S05 — Visualization + config (E)

| Поле | Значение |
|------|----------|
| **ID** | S05 |
| **Статус** | `завершено` |
| **dependsOn** | S03 |

## Цель / границы

**Входит:**

- visualization (E): Mermaid / Graphviz / viz-json graph views
- config sugar: `--level`, profiles, файлы конфигурации сверх MVP defaults
- metadata (U): плагинные экстракторы

**Не входит:** TUI (S08), quality scores (S06), modifications (S07).

## Зависимости

Стабильный graph + diagnostics (S03). Может идти параллельно с S06. Нужен до S07 (удобный preview/отчёты).

## Источники

- Рабочие спеки (S05-A):
  - [`docs/20-features/analysis/visualization.md`](../../../docs/20-features/analysis/visualization.md)
  - [`docs/20-features/analysis/metadata.md`](../../../docs/20-features/analysis/metadata.md)
  - [`docs/35-configuration/s05-config.md`](../../../docs/35-configuration/s05-config.md) — `project-analyzer.conf` (INI-like)
  - [`docs/35-configuration/project-analyzer.conf.example`](../../../docs/35-configuration/project-analyzer.conf.example) — шаблон со всеми ключами в комментариях
  - [`docs/40-development/analysis-levels.md`](../../../docs/40-development/analysis-levels.md)
  - CLI: [`docs/50-cli/s05-flags.md`](../../../docs/50-cli/s05-flags.md)
- Blueprint (архив):
  - [visualization---E](../../../.dep/.blueprint/20-features/visualization---E/README.md)
  - [metadata---U](../../../.dep/.blueprint/20-features/metadata---U/README.md)
  - [`35-configurations/`](../../../.dep/.blueprint/35-configurations/README.md)

## CLI / short (сводка)

| Long | Short | Заметка |
|------|-------|---------|
| `--mermaid` | `-m` | |
| `--graphviz` | `-gr` | `-g` = graph |
| `--viz-json` | `-vj` | ≠ `--json` / `-j` |
| `--metadata` | `-me` | `-m` = mermaid |
| `--level` | `-l` | сахар 1..5 |
| `--profile` | `-pr` | |
| `--config` | `-cf` | путь к `.conf` |

Не в default-all (кроме раскрытия level/profile). Help: `operations · s05` + `config · s05`.

## Подэтапы

| ID | Название | Статус |
|----|----------|--------|
| S05-A | Спека viz + config + metadata | `завершено` (accepted) |
| S05-B | Visualization reporters | `завершено` |
| S05-C | Profiles / `--level` / config files | `завершено` |
| S05-D | Metadata extractors + тесты | `завершено` |

## Задачи

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| S05-001 | Спека visualization в docs | высокий | verified | S03-007 | [visualization](../../../docs/20-features/analysis/visualization.md) | [REQ-009](../traceability.md#req-009) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-002 | Спека config/profiles/`--level` | высокий | verified | S03-007 | [s05-config](../../../docs/35-configuration/s05-config.md) | [REQ-010](../traceability.md#req-010) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-003 | Спека metadata extractors | средний | verified | S03-007 | [metadata](../../../docs/20-features/analysis/metadata.md) | [REQ-011](../traceability.md#req-011) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-004 | Mermaid / Graphviz / JSON viz output | высокий | verified | S05-001 | [visualization](../../../docs/20-features/analysis/visualization.md) | [REQ-009](../traceability.md#req-009) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-005 | Profiles + `--level` как сахар над флагами | высокий | verified | S05-002 | [s05-config](../../../docs/35-configuration/s05-config.md) | [REQ-010](../traceability.md#req-010) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-006 | Загрузка project/user config files | высокий | verified | S05-002 | [s05-config](../../../docs/35-configuration/s05-config.md) | [REQ-010](../traceability.md#req-010) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-007 | Metadata provider plugins | средний | verified | S05-003 | [metadata](../../../docs/20-features/analysis/metadata.md) | [REQ-011](../traceability.md#req-011) | [Исторический TODO](../todo-checklist.md#s05) |
| S05-008 | Тесты AC + approve | высокий | verified | S05-004, S05-005, S05-006, S05-007 | [s05-flags](../../../docs/50-cli/s05-flags.md) | [REQ-012](../traceability.md#req-012) | [Исторический TODO](../todo-checklist.md#s05) |

## Чеклист этапа

- [x] S05-A: спеки viz, config, metadata в `docs/`
- [x] S05-B: Mermaid/Graphviz/JSON работают
- [x] S05-C: profiles и `--level` = композиция инспекторов
- [x] S05-D: metadata extractors + тесты
- [x] Exit criteria + approve

## Exit criteria

1. Viz-вывод соответствует спеке; `--level` не зашит в инспекторы.
2. Config hierarchy задокументирована и покрыта тестами happy-path.
3. Approve владельца (нужен для S07 вместе с S06).
