---
title: "ADR-018 · Versioned JSON envelope, atomic replace, backups и opaque refs"
status: review
---

# ADR-018 · Versioned JSON envelope, atomic replace, backups и opaque refs

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../30-architecture/data-model.md).

## Решение

Versioned JSON envelope, atomic replace, backups и opaque refs.

## Последствия

Нет БД, изменения профилей не меняют Job snapshot; corruption recovery.
