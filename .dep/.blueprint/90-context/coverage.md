---
title: "Итог покрытия интервью"
status: review
---

# Матрица покрытия

| Тема | Статус | Доказательство / контракт | Блокирует проектную готовность |
|---|---|---|---|
| Цели, аудитория, MVP | подтверждено | ADR-001–006; [scope](../00-project/scope.md) | нет |
| Возможности/Core | подтверждено | ADR-007–009,014,015; [features](../20-features/README.md) | нет |
| Explorer | подтверждено | ADR-010; [Explorer](../20-features/explorer.md) | нет |
| UX/доступ | подтверждено и делегировано | ADR-006,010,016,024; [GUI](../50-user/README.md), [CLI/TUI и паритет](../50-user/terminal.md) | нет |
| Данные/состояния/хранение | подтверждено и делегировано | ADR-012–014,018,019,025; [модель](../30-architecture/data-model.md), [общие профили и оформление](../35-configurations/profiles.md) | нет |
| Архитектура и интеграции | подтверждено и делегировано | ADR-003,005,011,015,017,021; [contracts](../30-architecture/contracts.md) | нет |
| Technology/operations/security | подтверждено и делегировано | ADR-008,011,013,020,022,023; [security](../30-architecture/security.md) | нет |
| Приёмка и план | делегировано | ADR-016; [AC](../40-development-guidelines/testing.md), [Roadmap](../80-roadmap/roadmap.md) | нет |
| AS-IS | статически подтверждено | [baseline](../80-roadmap/baseline.md), [drift](../80-roadmap/drift.md) | нет для спецификации; да для verified release |
| Runtime конкретных backends/OS/version | отложено до проверок | T-005,T-016,T-018,T-020; capability gating | нет для проектирования; release gate |
| Постоянный Worker/Orchestrator/Server, публичный/multi-user | отложено | ADR-004,006; E5–E7 | нет |

Q-001–Q-014 охват согласован; Q-015 делегирует детали. Интервью завершено по ответам из ветки `skls`. Открытые технические вопросы отслеживаются в [реестре](../70-adr/open-questions.md). Принятие итогового Blueprint остаётся за владельцем. Runtime и performance не подтверждены.
