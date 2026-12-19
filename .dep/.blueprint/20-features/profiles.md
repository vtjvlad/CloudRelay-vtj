---
title: "FEAT-004 — Profile Manager"
status: review
---

# FEAT-004 — профили

REQ-004,REQ-011. Владелец создаёт, редактирует, клонирует и архивирует шесть видов профилей. Пример: Connection VPS-A → Rclone version/config → Transfer StableDrive → Filter SkipMetadata → Task template с endpoints и refs → Workspace active defaults, tabs, bookmarks. Ссылки вместо дублирования; при постановке Job фиксирует значения и ревизии.

Пользователь видит effective settings с происхождением. Изменение шаблона не меняет queued snapshot. Некорректная ссылка/несовместимый узел/значение/Keychain item блокирует запуск, предлагается исправление. Удаление используемого профиля требует замены ссылок или архивации; исторические snapshots сохраняются.

Export: schemaVersion, объекты, references, без secrets и содержимого внешнего config по умолчанию. Import предварительно показывает изменения/пропуски; конфликт ID — оставить, копировать с remap UUID, или явно заменить с backup. Весь согласованный граф атомарно или ничего. Недоступные пути/секреты отмечены missing, не создаются подставные credentials.

Приёмка: compose/restart, изменение Transfer не меняет job, запрет dangling refs, import/export без секретов, backup restore. [Модель](../30-architecture/data-model.md), [приоритеты](../35-configurations/profiles.md), [TODO](../80-roadmap/todo.md): T-002, T-003, T-019.
