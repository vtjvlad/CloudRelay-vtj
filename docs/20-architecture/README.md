---
title: "Архитектура"
status: review
mvp: true
source: "../../.dep/.blueprint/30-architecture/README.md"
---

# Архитектура

## Целевой контекст

Пользователь → SwiftUI/AppKit, CLI или TUI → общий слой прикладных операций → CoreEngine / ExplorerKit / MediaKit → Domain и адаптеры → rclone CLI/RC, Mac FS, VPS FS и облака. Все интерфейсы используют общие persistence, endpoint model и очередь. Тяжёлый I/O выполняется вне MainActor.

- [Публичные контракты и модули](contracts.md)
- [Модель данных и хранение](data-model.md)
- [Безопасность и ошибки](security.md)

## Границы

GUI, CLI и TUI передают типизированные запросы общему слою операций. Core и адаптеры отвечают за сборку argv, проверку возможностей, подтверждения и исполнение. Клиентский процесс может работать при закрытом GUI; согласованность записи и планирования определяется [контрактом общего состояния](data-model.md). Core планирует и исполняет задачи; Explorer управляет навигацией/selection и вызывает Core для операций, не запускает параллельные неподконтрольные задачи. Domain не зависит от AppKit и macOS-only API. Transport реализует доступ к узлам и cancellation; RcloneAdapter оборачивает конкретную версию/CLI/RC; Persistence атомарно сохраняет state. MediaKit использует limited read + OS media services. Будущий Worker сможет реализовать тот же Executor interface через протокол отдельно; ни network-daemon, ни публичный API в MVP.

AS-IS в [baseline](../../handbook/context/implementation-baseline.md), ключевые разрывы в [drift](../../handbook/context/drift.md).

- [Системный контекст](system-context.md)
