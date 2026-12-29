---
title: "ADR-012 · JSON/plist для локального состояния"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-012-local-storage.md"
id: "ADR-012"
---

# ADR-012 · JSON/plist для локального состояния

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-011. [Связанный документ](../../docs/20-architecture/data-model.md).

## Решение

JSON/plist для локального состояния.

## Последствия

SQLite не входит в MVP. Нужны версионирование схем, атомарные записи и политика секретов; детали уточняются.
