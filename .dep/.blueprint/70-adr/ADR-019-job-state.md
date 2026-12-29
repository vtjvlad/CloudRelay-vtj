---
title: "ADR-019 · Durable job state machine; unknownOutcome/locks/consent digest, safe retries"
status: review
---

# ADR-019 · Durable job state machine; unknownOutcome/locks/consent digest, safe retries

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../20-features/tasks.md).

## Решение

Durable job state machine; unknownOutcome/locks/consent digest, safe retries.

## Последствия

Прерванная или неопределённая destructive job не повторяется автоматически.
