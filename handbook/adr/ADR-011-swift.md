---
title: "ADR-011 · Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-011-swift.md"
id: "ADR-011"
---

# ADR-011 · Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC

**Статус решения:** принято владельцем.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-010. [Связанный документ](../../docs/10-technology/README.md).

## Решение

Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC.

## Последствия

По возможности переиспользовать текущий код, отделить системно-зависимые адаптеры от ядра. Rust и Go не выбраны для MVP.
