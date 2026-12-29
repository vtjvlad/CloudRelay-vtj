---
title: "ADR-019 · Durable job state machine; unknownOutcome/locks/consent digest, safe retries"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-019-job-state.md"
id: "ADR-019"
---

# ADR-019 · Durable job state machine; unknownOutcome/locks/consent digest, safe retries

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-features/tasks/README.md).

## Решение

Durable job state machine; unknownOutcome/locks/consent digest, safe retries.

## Последствия

Прерванная или неопределённая destructive job не повторяется автоматически.
