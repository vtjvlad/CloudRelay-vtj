---
title: "ADR-021 · Явный staging DAG, verified results и cleanup lease"
status: review
---

# ADR-021 · Явный staging DAG, verified results и cleanup lease

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../20-features/routing.md).

## Решение

Явный staging DAG, verified results и cleanup lease.

## Последствия

Условный выигрыш traffic; не удалять источник/stage при unknown/partial.
