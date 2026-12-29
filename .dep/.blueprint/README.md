---
title: "CloudRelay Blueprint v1"
status: review
source: "prompt.md"
---

# CloudRelay — Blueprint v1

**Статус: готов к согласованию, не принят автоматически.** Режим AS-IS + TO-BE; 2026-12-20.

CloudRelay — персональное приложение с тремя интерфейсами: нативный macOS GUI, командный CLI и интерактивный TUI. Оно объединяет управление rclone, файловый менеджер и основу будущего Cloud Orchestrator. MVP: **Core + Explorer во всех трёх интерфейсах**, улучшенное SSH без обязательного сервера. [Правило функционального паритета](50-user/terminal.md) действует для каждого последующего изменения пользовательской возможности. Worker, Orchestrator, Server, публичный и многопользовательский режимы отложены.

[История интервью](prompt.md) сохраняет решения владельца. Blueprint содержит целевые контракты и правила ведения документации. [Рабочая спецификация](../../docs/README.md) описывает контракты продукта, а [handbook](../../handbook/README.md) содержит действующий план, ADR и доказательства текущей реализации.

| Раздел | Содержание |
|---|---|
| [00-project](00-project/README.md) | Цели, границы, требования |
| [10-technology](10-technology/README.md) | Стек и интеграции |
| [15-build-system](15-build-system/README.md) | Сборка и релизы |
| [20-features](20-features/README.md) | Возможности и сценарии |
| [30-architecture](30-architecture/README.md) | Модули, контракты, данные, безопасность |
| [35-configurations](35-configurations/README.md) | Профили и приоритеты |
| [40-development-guidelines](40-development-guidelines/README.md) | Разработка, тесты и производительность |
| [50-user](50-user/README.md) | UI и пути пользователя |
| [60-documentation](60-documentation/README.md) | Поддержка документации |
| [70-adr](70-adr/README.md) | Правила ведения журнала ADR |
| [80-roadmap](80-roadmap/README.md) | Правила ведения роадмапа и TODO |
| [90-context](90-context/README.md) | Правила и индекс проектного контекста |
| [99-terminology](99-terminology/README.md) | Глоссарий |

Порядок работ и состояние реализации: [Roadmap](../../handbook/roadmap/development-sequence.md) → [TODO](../../handbook/roadmap/todo-checklist.md).
