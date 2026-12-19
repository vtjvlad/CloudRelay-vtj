---
title: "Правила разработки"
status: review
---

# Правила разработки


- Swift module boundaries по [архитектуре](../30-architecture/README.md), dependency injection, protocol adapters; сохранить пригодные части текущих исходников, разделить Model и UI постепенно.
- MainActor только UI state updates; IO, parsing больших листингов, media и сети async/off-main; cancellation propagates, generation token. Actors сериализуют persistence/scheduling, bounded concurrency. Ошибки типизированы, никаких silent catch для состояния процесса.
- Codable migrations, explicit unknown и неизменяемые ID. Test before migration; любое изменение destructive contract получает ADR и acceptance scenario.
- Не использовать реальный cloud endpoint/config в тестах без явного согласия; fixtures синтетические.

[Тестирование и качество](testing.md).
