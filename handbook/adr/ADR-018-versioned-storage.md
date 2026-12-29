---
title: "ADR-018 · Versioned JSON envelope, atomic replace, backups и opaque refs"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-018-versioned-storage.md"
id: "ADR-018"
---

# ADR-018 · Versioned JSON envelope, atomic replace, backups и opaque refs

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-architecture/data-model.md).

## Решение

Versioned JSON envelope, atomic replace, backups и opaque refs.

## Последствия

Нет БД, изменения профилей не меняют Job snapshot; corruption recovery.
