---
title: "Правила разработки"
status: review
mvp: true
source: "../../.dep/.blueprint/40-development-guidelines/README.md"
---

# Правила разработки

- Swift module boundaries по [архитектуре](../20-architecture/README.md), dependency injection, protocol adapters; сохранить пригодные части текущих исходников, разделить Model и UI постепенно.
- MainActor только UI state updates; IO, parsing больших листингов, media и сети async/off-main; cancellation propagates, generation token. Actors сериализуют persistence/scheduling, bounded concurrency. Ошибки типизированы, никаких silent catch для состояния процесса.
- Codable migrations, explicit unknown и неизменяемые ID. Test before migration; любое изменение destructive contract получает ADR и acceptance scenario.
- Каждую пользовательскую возможность проводить через общий контракт и реализовывать в GUI, CLI и TUI в рамках одной задачи или связанных задач одного этапа. При ревью сверять пути вызова, ошибки, согласие и тесты всех интерфейсов по [REQ-013](../50-terminal/shared-contract.md).
- Не использовать реальный cloud endpoint/config в тестах без явного согласия; fixtures синтетические.

[Тестирование и качество](testing.md).

[Производительность и условия замеров](performance.md).
