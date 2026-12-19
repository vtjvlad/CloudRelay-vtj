---
title: "Этапы разработки"
status: review
---

# Roadmap

Порядок работ (не даты и не обещание объёма за срок).

| Этап | Содержание | Зависимости / критерий выхода |
|---|---|---|
| E0 Baseline | Domain boundaries, сохранить текущий build/repro fixtures | T-001; compile baseline и module tests, без изменения внешних конфигов |
| E1 Foundation | JSON transactions, profiles, Keychain, transport, backup | T-002–T-004,T-019; AC-001,AC-004,AC-011 foundations |
| E2 Core | Rclone Manager, command compiler, queue, telemetry, route DAG | T-005–T-011; AC-002,AC-003,AC-005–007 на fake/local, SSH smoke |
| E3 Explorer | panes, identity/links, file operations, DnD, media/cache | T-012–T-016; AC-008–010, integration Core |
| E4 Stabilize MVP | security, real test endpoints/versions, migration/release, documentation | T-017,T-018,T-020; AC-001–012, actual macOS release build/open and tests |
| E5 Future Worker | Persistent detached executors, protocol/recovery | Отложено; отдельный blueprint after MVP |
| E6 Future Orchestrator | Distributed scheduling/coordination/automation | Отложено; после Worker contracts |
| E7 Future Server | Optional API/central control, later public/multi-user | Отложено; отдельные ACL/auth/privacy/ops decisions |

MVP = E0–E4. E5–E7 не являются требованиями готовности первого релиза. При неподтверждённых provider capabilities явно фиксировать условия и ограничения; не удалять требования без ADR. [TODO](todo.md), [приёмка](../40-development-guidelines/testing.md).
