---
title: S07 — Modifications / enhancement
status: draft
mvp: false
source: .dep/.blueprint/20-features/modifications, file-enhancement-functions---E--I--F
---

# S07 — Modifications / enhancement

| Поле | Значение |
|------|----------|
| **ID** | S07 |
| **Статус** | `завершено` |
| **dependsOn** | S05, S06 |

## Цель / границы

**Входит:** подсистема модификации файлов с safety-first: preview, dry-run, backup, undo, selective apply, change reports; затем code/import ops, env installs, comments, AI mods.

**Не входит:** скрытые автоправки без запроса; TUI (S08) — только CLI/API ops на этом этапе; системные PM (apt/brew/…); крупный multi-file refactor.

## Зависимости

Нужны validation (S03), удобные отчёты/viz/config (S05), quality signals (S06). Открывает S08.

## Источники

- Рабочие спеки (S07-A, `accepted`):
  - [`docs/20-features/modifications/README.md`](../../../docs/20-features/modifications/README.md)
  - [`docs/20-features/modifications/safety.md`](../../../docs/20-features/modifications/safety.md)
  - [`docs/20-features/modifications/code-ops.md`](../../../docs/20-features/modifications/code-ops.md)
  - [`docs/20-features/modifications/imports-exports-ops.md`](../../../docs/20-features/modifications/imports-exports-ops.md)
  - [`docs/20-features/modifications/environment-ops.md`](../../../docs/20-features/modifications/environment-ops.md)
  - [`docs/20-features/modifications/comments-ops.md`](../../../docs/20-features/modifications/comments-ops.md)
  - [`docs/20-features/modifications/ai-mods.md`](../../../docs/20-features/modifications/ai-mods.md)
  - CLI: [`docs/50-cli/s07-flags.md`](../../../docs/50-cli/s07-flags.md)
- Blueprint (архив):
  - [modifications/](../../../.dep/.blueprint/20-features/modifications/README.md)
  - [file-enhancement-functions---E--I--F](../../../.dep/.blueprint/20-features/file-enhancement-functions---E--I--F/README.md)

## CLI / short (сводка)

| Long | Short | Заметка |
|------|-------|---------|
| `--format` | `-f` | normalize / format |
| `--sort-imports` | `-si` | sort import blocks |
| `--fix-imports` | `-fi` | unused/broken imports |
| `--fix-exports` | `-fe` | unused exports |
| `--strip-comments` | `-sc` | remove comments |
| `--install-deps` | `-id` | PM install (dangerous) |
| `--ai-modify` | `-am` | AI patch (optional) |
| `--apply` | `-ap` | write/exec |
| `--dry-run` | `-dr` | no write (wins over apply) |
| `--undo` | `-u` | restore backup |

Не в default-all / `--level`. Без `--apply` = preview. Help: `operations · s07`.

## Подэтапы

| ID | Название | Статус |
|----|----------|--------|
| S07-A | Спека safety + ops | `завершено` (docs `accepted`) |
| S07-B | Safety-каркас | `завершено` |
| S07-C | Code / import / env / comments ops | `завершено` |
| S07-D | AI mods (optional) + тесты | `завершено` |

## Задачи

| ID | Задача | priority | status | dependsOn | spec | AC | evidence |
|---|---|---|---|---|---|---|---|
| S07-001 | Спека safety (preview/backup/undo/dry-run) | высокий | verified | S05-008, S06-007 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-002 | Спека modification ops (code/imports/env/comments) | высокий | verified | S07-001 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-003 | Safety-каркас в core (без реальных ops) | высокий | verified | S07-001 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-004 | Code ops (format/normalize/sort imports…) | высокий | verified | S07-003, S07-002 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-005 | Imports/exports fix ops | высокий | verified | S07-004 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-006 | Environment install ops (явный opt-in) | средний | verified | S07-003 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-007 | Comments ops | средний | verified | S07-003 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-008 | AI modification provider (optional) | низкий | verified | S07-003, S06-005 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |
| S07-009 | Фикстуры, rollback-тесты, approve | высокий | verified | S07-004, S07-005, S07-006, S07-007, S07-008 | [README](../../../docs/20-features/modifications/README.md) | [REQ-014](../traceability.md#req-014) | [Исторический TODO](../todo-checklist.md#s07) |

## Чеклист этапа

- [x] S07-A: спеки safety и ops в `docs/`
- [x] S07-B: preview/dry-run/backup/undo работают
- [x] S07-C: code/import/(env)/comments ops
- [x] S07-D: AI mods optional; тесты rollback
- [x] Default = no mutate без явного запроса
- [x] Exit criteria + approve

## Exit criteria

1. Любая мутация требует явного запроса и поддерживает dry-run. — **сделано**
2. Backup/undo покрыты тестами на фикстурах. — **сделано**
3. Approve → S08. — **сделано** (спека accepted владельцем; реализация зелёная)
