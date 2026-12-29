---
title: "Каталог требований"
status: review
mvp: true
source: "../../.dep/.blueprint/00-project/requirements.md"
---

# Каталог требований

Возможности согласованы владельцем, конкретные критерии делегированы. Статус реализации — [AS-IS](../../handbook/context/implementation-baseline.md).

| ID | Проверяемое требование | Источник | Контракт / критерий |
|---|---|---|---|
| REQ-001 | Local rclone, несколько SSH-профилей, диагностика и независимый режим Mac | ADR-003,005,011 | [Исполнение](../20-features/execution/README.md): отказ VPS не блокирует локальную задачу |
| REQ-002 | Несколько версий rclone, stable/beta, config, remotes, auth, install/update/rollback Mac/VPS | ADR-008 | [Manager](../20-features/rclone-manager/README.md): смена версии без перезаписи рабочей |
| REQ-003 | Basic/Advanced/Expert, версионные параметры, preview команды | ADR-009 | [Команды](../20-features/commands/README.md): корректный argv и проверки риска |
| REQ-004 | Общие для GUI, CLI и TUI профили Connection, Rclone, Transfer, Filter, Task, Workspace и их импорт/экспорт. Функции, видимость и подключения настраиваются в общем профиле. Оформление и необходимые несовместимые параметры привязаны к конкретному интерфейсу в рамках этого профиля. | ADR-006,007,012,013,025 | [Правила профилей](../35-configuration/profiles.md), [операции](../20-features/profiles/README.md), AC-004 и AC-013 |
| REQ-005 | Постоянная очередь, параллелизм, зависимости, приоритеты, контроль, retries, recovery | ADR-014 | [Задачи](../20-features/tasks/README.md): restart, stop и неопределённый исход |
| REQ-006 | Общий и файловый мониторинг, история, логи | ADR-014 | [Задачи](../20-features/tasks/README.md): telemetry отдельно от outcome |
| REQ-007 | Ручной/автоматический маршрут, staging, multi-destination | ADR-015 | [Маршруты](../20-features/routing/README.md): DAG, preview, частичный отказ |
| REQ-008 | Вкладки, две панели, список/таблица/сетка/галерея, поиск, закладки, навигация | ADR-010 | [Explorer](../20-features/explorer/README.md): независимость панелей |
| REQ-009 | Файловые и массовые операции, DnD, ссылки, конфликты, очередь Core Mac/VPS/cloud | ADR-010 | [Explorer](../20-features/explorer/README.md): безопасность идентификации и результат по каждому файлу |
| REQ-010 | Фото/видео, Quick Look, метаданные, кэш | ADR-010 | [Медиа](../20-features/media/README.md): bounded preview, отмена, fallback |
| REQ-011 | JSON/plist, Keychain, backup, сохранение внешних configs, export без secrets | ADR-012,013 | [Модель](../20-architecture/data-model.md), [безопасность](../20-architecture/security.md) |
| REQ-012 | Модульный Swift UI/Core/Explorer, возможность следующего этапа без обязательного Worker | ADR-003,004,011 | [Архитектура](../20-architecture/README.md), [сборка](../15-build-system/README.md) |
| REQ-013 | Полный функциональный паритет macOS GUI, CLI и интерактивного TUI в MVP и при каждом последующем изменении пользовательской возможности | ADR-024 | [Терминальный интерфейс](../50-terminal/shared-contract.md), AC-013: общие операции, результаты и ограничения безопасности, проверенные во всех трёх интерфейсах |

[Трассировка](../../handbook/roadmap/traceability.md) и [TODO](../../handbook/roadmap/mvp-backlog.md).
