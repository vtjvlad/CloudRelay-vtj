---
title: "Каталог требований"
status: review
source: "../prompt.md"
---

# Требования MVP

Возможности согласованы владельцем, конкретные критерии делегированы. Статус реализации — [AS-IS](../80-roadmap/baseline.md).

| ID | Проверяемое требование | Источник | Контракт / критерий |
|---|---|---|---|
| REQ-001 | Local rclone, несколько SSH-профилей, диагностика и независимый режим Mac | ADR-003,005,011 | [Исполнение](../20-features/execution.md): отказ VPS не блокирует локальную задачу |
| REQ-002 | Несколько версий rclone, stable/beta, config, remotes, auth, install/update/rollback Mac/VPS | ADR-008 | [Manager](../20-features/rclone-manager.md): смена версии без перезаписи рабочей |
| REQ-003 | Basic/Advanced/Expert, версионные параметры, preview команды | ADR-009 | [Команды](../20-features/commands.md): корректный argv и проверки риска |
| REQ-004 | Connection, Rclone, Transfer, Filter, Task, Workspace и импорт/экспорт | ADR-006,007,012,013 | [Профили](../20-features/profiles.md): ссылки и revision сохраняются |
| REQ-005 | Постоянная очередь, параллелизм, зависимости, приоритеты, контроль, retries, recovery | ADR-014 | [Задачи](../20-features/tasks.md): restart, stop и неопределённый исход |
| REQ-006 | Общий и файловый мониторинг, история, логи | ADR-014 | [Задачи](../20-features/tasks.md): telemetry отдельно от outcome |
| REQ-007 | Ручной/автоматический маршрут, staging, multi-destination | ADR-015 | [Маршруты](../20-features/routing.md): DAG, preview, частичный отказ |
| REQ-008 | Вкладки, две панели, список/таблица/сетка/галерея, поиск, закладки, навигация | ADR-010 | [Explorer](../20-features/explorer.md): независимость панелей |
| REQ-009 | Файловые и массовые операции, DnD, ссылки, конфликты, очередь Core Mac/VPS/cloud | ADR-010 | [Explorer](../20-features/explorer.md): безопасность идентификации и результат по каждому файлу |
| REQ-010 | Фото/видео, Quick Look, метаданные, кэш | ADR-010 | [Медиа](../20-features/media.md): bounded preview, отмена, fallback |
| REQ-011 | JSON/plist, Keychain, backup, сохранение внешних configs, export без secrets | ADR-012,013 | [Модель](../30-architecture/data-model.md), [безопасность](../30-architecture/security.md) |
| REQ-012 | Модульный Swift UI/Core/Explorer, возможность следующего этапа без обязательного Worker | ADR-003,004,011 | [Архитектура](../30-architecture/README.md), [сборка](../15-build-system/README.md) |

[Трассировка](../90-context/traceability.md) и [TODO](../80-roadmap/todo.md).
