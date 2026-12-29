---
title: "ADR-009 · Basic + Advanced + Expert; параметры зависят от выбранной версии rclone"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-009-command-levels.md"
id: "ADR-009"
---

# ADR-009 · Basic + Advanced + Expert; параметры зависят от выбранной версии rclone

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-008. [Связанный документ](../../docs/20-features/commands/README.md).

## Решение

Basic + Advanced + Expert; параметры зависят от выбранной версии rclone.

## Последствия

Нативные формы основных команд, редактор flags и универсальный конструктор. Требуются правила безопасного исполнения и валидации.
