---
title: "Трассировка требований"
status: review
---

# Требование → сценарий/контракт → AC → задачи

| REQ | Feature / основной сценарий | Архитектурная граница | AC | TODO |
|---|---|---|---|---|
| REQ-001 | FEAT-001 Local/SSH | Transport, Endpoint | AC-001 | T-004,T-008,T-017,T-018 |
| REQ-002 | FEAT-002 version/config change & rollback | RcloneAdapter | AC-002 | T-005,T-006,T-018 |
| REQ-003 | FEAT-003 compile/preview/consent | CommandCompiler | AC-003 | T-007,T-017 |
| REQ-004 | FEAT-004, [общий профиль и оформление](../35-configurations/profiles.md), compose/export/import | Persistence, Profile, InterfacePreferences | AC-004 | T-002,T-003,T-019 |
| REQ-005 | FEAT-005 queue/recovery | JobEngine, Attempt | AC-005 | T-008,T-009,T-017 |
| REQ-006 | FEAT-005 telemetry/history | ProcessEvent, JobEngine | AC-006 | T-010 |
| REQ-007 | FEAT-006 stage/fan-out | RoutePlanner, RoutePlan | AC-007 | T-011,T-017,T-018 |
| REQ-008 | FEAT-007 panes/navigation/filter | ExplorerKit, PaneState | AC-008 | T-012,T-016 |
| REQ-009 | FEAT-007 DnD/conflicts/links | EndpointAdapter, FileEntry | AC-009 | T-013,T-014,T-017,T-018 |
| REQ-010 | FEAT-008 preview/budget | MediaKit, ResourceLease | AC-010 | T-015,T-016,T-018 |
| REQ-011 | FEAT-004 safe persistence + FEAT-002 config backup | Persistence, SecretStore, RcloneAdapter | AC-011 | T-002,T-003,T-006,T-017,T-019 |
| REQ-012 | Module boundaries, build | Domain, adapters, GUI/CLI/TUI | AC-012 | T-001,T-020,T-021 |
| REQ-013 | FEAT-009, [паритет GUI/CLI/TUI](../50-user/terminal.md) для сценариев REQ-001–REQ-012 | Прикладные операции, Persistence, JobEngine, три интерфейса | AC-013 | T-021, T-004–T-016 и T-019 в границах пользовательских сценариев, T-022,T-020 |

Ссылки: [каталог](../00-project/requirements.md), [функции](../20-features/README.md), [архитектура](../30-architecture/contracts.md), [приёмка](../40-development-guidelines/testing.md), [TODO](../80-roadmap/todo.md). Проверка покрытия относится к проектной документации, не тестам продукта.
