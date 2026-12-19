---
title: "Архитектура"
status: review
---

# Архитектура


## Целевой контекст

Пользователь → SwiftUI/AppKit → CoreEngine / ExplorerKit → Domain interfaces → Local/SSH adapters → rclone CLI/RC, Mac FS, VPS FS и облака. CoreEngine и ExplorerKit используют общую persistence и endpoint model; heavy IO не на MainActor.

- [Публичные контракты и модули](contracts.md)
- [Модель данных и хранение](data-model.md)
- [Безопасность и ошибки](security.md)

## Границы

UI зависит от Domain/Core API, не формирует raw shell. Core планирует и исполняет задачи; Explorer управляет навигацией/selection и вызывает Core для операций, не запускает параллельные неподконтрольные задачи. Domain не зависит от AppKit и macOS-only API. Transport реализует доступ к узлам и cancellation; RcloneAdapter оборачивает конкретную версию/CLI/RC; Persistence атомарно сохраняет state. MediaKit использует limited read + OS media services. Будущий Worker сможет реализовать тот же Executor interface через протокол отдельно; ни network-daemon, ни публичный API в MVP.

AS-IS в [baseline](../80-roadmap/baseline.md), ключевые разрывы в [drift](../80-roadmap/drift.md).
