---
title: "Бэклог первого релиза"
status: review
mvp: true
source: "../../.dep/.blueprint/80-roadmap/README.md"
---

# Бэклог первого релиза

Рабочий TODO хранится в таблицах этапов. Подзадачи имеют собственные ID и прямые зависимости. [Чек-лист](todo-checklist.md) отражает их статусы, а [роадмап](development-sequence.md) показывает прогресс по этапам.

| Блок открытых вопросов | Где уточнить и проверить |
|---|---|
| Синтаксис CLI, формат вывода, библиотека и клавиши TUI, владение состоянием | T-021.01–03, [E0](stages/E0-baseline.md) |
| Поддержка rclone и backend, remote links, range, server-side copy | T-005.01–03, T-013.04–05, T-015.02–03, T-018.01–02 |
| Разрыв SSH и неопределённый исход, тайм-ауты upload | T-004.03–04, T-014.06, T-017.01 |
| Swift API и оптимизация в пределах утверждённых требований | Уточнять в T-001.06, T-021.02, T-016.02 и связанных контрактах |
| Утверждение Blueprint и переходы между этапами | Решение владельца по [открытым вопросам](../adr/open-questions.md) и критериям выхода |

Работа E0 начинается с проверки текущего GUI и выделения общих границ. Сценарии E1–E4 идут по зависимостям. Worker, Orchestrator, Server и многопользовательская работа остаются вне MVP.

- [E0 — Baseline](stages/E0-baseline.md)
- [E1 — Foundation](stages/E1-foundation.md)
- [E2 — Core](stages/E2-core.md)
- [E3 — Explorer](stages/E3-explorer.md)
- [E4 — Stabilize MVP](stages/E4-stabilize-mvp.md)
- [Чек-лист реализации](todo-checklist.md)
