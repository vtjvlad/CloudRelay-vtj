---
title: "ADR-020 · Backend capability gating, typed endpoints и безопасная link/conflict identity"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-020-backend-capabilities.md"
id: "ADR-020"
---

# ADR-020 · Backend capability gating, typed endpoints и безопасная link/conflict identity

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-features/explorer/README.md).

## Решение

Backend capability gating, typed endpoints и безопасная link/conflict identity.

## Последствия

Видимость неоднозначных объектов, read-only там, где нет безопасного mutation; Skip default.
