---
title: "Трассировка требований"
status: review
mvp: true
source: "../../.dep/.blueprint/00-project/requirements.md"
---

# Трассировка требований

| REQ | Контракт | Приёмка | Задачи | Этапы | Сценарий | Архитектурная граница |
|---|---|---|---|---|---|---|
| REQ-001 | [REQ-001](../../docs/20-features/execution/README.md) | [AC-001](../../docs/40-development/testing.md) | T-004, T-008, T-017, T-018 | [E1](stages/E1-foundation.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-001 Local/SSH | Transport, Endpoint |
| REQ-002 | [REQ-002](../../docs/20-features/rclone-manager/README.md) | [AC-002](../../docs/40-development/testing.md) | T-005, T-006, T-018 | [E2](stages/E2-core.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-002 version/config change & rollback | RcloneAdapter |
| REQ-003 | [REQ-003](../../docs/20-features/commands/README.md) | [AC-003](../../docs/40-development/testing.md) | T-007, T-017 | [E2](stages/E2-core.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-003 compile/preview/consent | CommandCompiler |
| REQ-004 | [REQ-004](../../docs/20-features/profiles/README.md) | [AC-004](../../docs/40-development/testing.md) | T-002, T-003, T-019 | [E1](stages/E1-foundation.md) | FEAT-004, [общий профиль и оформление](../../.dep/.blueprint/35-configurations/profiles.md), compose/export/import | Persistence, Profile, InterfacePreferences |
| REQ-005 | [REQ-005](../../docs/20-features/tasks/README.md) | [AC-005](../../docs/40-development/testing.md) | T-008, T-009, T-017 | [E2](stages/E2-core.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-005 queue/recovery | JobEngine, Attempt |
| REQ-006 | [REQ-006](../../docs/20-features/tasks/README.md) | [AC-006](../../docs/40-development/testing.md) | T-010 | [E2](stages/E2-core.md) | FEAT-005 telemetry/history | ProcessEvent, JobEngine |
| REQ-007 | [REQ-007](../../docs/20-features/routing/README.md) | [AC-007](../../docs/40-development/testing.md) | T-011, T-017, T-018 | [E2](stages/E2-core.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-006 stage/fan-out | RoutePlanner, RoutePlan |
| REQ-008 | [REQ-008](../../docs/20-features/explorer/README.md) | [AC-008](../../docs/40-development/testing.md) | T-012, T-016 | [E3](stages/E3-explorer.md) | FEAT-007 panes/navigation/filter | ExplorerKit, PaneState |
| REQ-009 | [REQ-009](../../docs/20-features/explorer/README.md) | [AC-009](../../docs/40-development/testing.md) | T-013, T-014, T-017, T-018 | [E3](stages/E3-explorer.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-007 DnD/conflicts/links | EndpointAdapter, FileEntry |
| REQ-010 | [REQ-010](../../docs/20-features/media/README.md) | [AC-010](../../docs/40-development/testing.md) | T-015, T-016, T-018 | [E3](stages/E3-explorer.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-008 preview/budget | MediaKit, ResourceLease |
| REQ-011 | [REQ-011](../../docs/20-features/profiles/README.md) | [AC-011](../../docs/40-development/testing.md) | T-002, T-003, T-006, T-017, T-019 | [E1](stages/E1-foundation.md), [E2](stages/E2-core.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-004 safe persistence + FEAT-002 config backup | Persistence, SecretStore, RcloneAdapter |
| REQ-012 | [REQ-012](../../docs/15-build-system/README.md) | [AC-012](../../docs/40-development/testing.md) | T-001, T-020, T-021 | [E0](stages/E0-baseline.md), [E4](stages/E4-stabilize-mvp.md) | Module boundaries, build | Domain, adapters, GUI/CLI/TUI |
| REQ-013 | [REQ-013](../../docs/50-terminal/shared-contract.md) | [AC-013](../../docs/40-development/testing.md) | T-004, T-005, T-006, T-007, T-008, T-009, T-010, T-011, T-012, T-013, T-014, T-015, T-016, T-019, T-020, T-021, T-022 | [E0](stages/E0-baseline.md), [E1](stages/E1-foundation.md), [E2](stages/E2-core.md), [E3](stages/E3-explorer.md), [E4](stages/E4-stabilize-mvp.md) | FEAT-009, [паритет GUI/CLI/TUI](../../.dep/.blueprint/50-user/terminal.md) для сценариев REQ-001–REQ-012 | Прикладные операции, Persistence, JobEngine, три интерфейса |

Идентификаторы соответствуют [каталогу требований](../../docs/00-project/requirements.md).
