---
title: "ADR-007 · Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace"
status: review
---

# ADR-007 · Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-006. [Связанный документ](../35-configurations/profiles.md).

## Решение

Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace.

## Последствия

Композиция профилей через ссылки; контракты хранения, приоритетов и жизненного цикла предстоит определить.
