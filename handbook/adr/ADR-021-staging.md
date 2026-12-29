---
title: "ADR-021 · Явный staging DAG, verified results и cleanup lease"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-021-staging.md"
id: "ADR-021"
---

# ADR-021 · Явный staging DAG, verified results и cleanup lease

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-features/routing/README.md).

## Решение

Явный staging DAG, verified results и cleanup lease.

## Последствия

Условный выигрыш traffic; не удалять источник/stage при unknown/partial.
