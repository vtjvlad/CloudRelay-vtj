---
title: "ADR-007 · Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-007-profile-types.md"
id: "ADR-007"
---

# ADR-007 · Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-006. [Связанный документ](../../docs/35-configuration/profiles.md).

## Решение

Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace.

## Последствия

Композиция профилей через ссылки; контракты хранения, приоритетов и жизненного цикла предстоит определить.
