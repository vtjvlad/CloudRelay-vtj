---
title: "Контекст проекта"
status: review
mvp: true
source: "../../.dep/.blueprint/90-context/project-context-spec.md"
---

# Контекст проекта

## Действующие договорённости

Первый MVP включает Core + Explorer и улучшенный SSH. Паритет GUI, CLI и TUI действует с MVP и сохраняется на последующих этапах. Общий профиль связывает параметры поведения и оформления трёх интерфейсов по одному ID. См. [ADR-024](../adr/ADR-024-interface-parity.md) и [ADR-025](../adr/ADR-025-shared-profiles.md).

## Состояние и ограничения

Blueprint находится на согласовании. [AS-IS](implementation-baseline.md) содержит текущий снимок `skls` на `c354b97` и историю сверок. Целевые возможности и незакрытые расхождения видны в [матрице покрытия](coverage.md) и [реестре расхождений](drift.md). Worker, Orchestrator и Server отложены до этапов после MVP. [Открытые вопросы](../adr/open-questions.md) включают терминальные детали и проверку возможностей провайдеров.

## Текущий этап

E0 завершён по реализации. Следующий этап — E1 Foundation. [План](../roadmap/development-sequence.md).
