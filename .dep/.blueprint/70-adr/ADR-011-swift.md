---
title: "ADR-011 · Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC"
status: review
---

# ADR-011 · Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-010. [Связанный документ](../10-technology/README.md).

## Решение

Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC.

## Последствия

По возможности переиспользовать текущий код, отделить системно-зависимые адаптеры от ядра. Rust и Go не выбраны для MVP.
