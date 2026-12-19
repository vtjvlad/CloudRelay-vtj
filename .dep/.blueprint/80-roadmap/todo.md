---
title: "Декомпозиция задач"
status: review
---

# TODO

Все задачи **запланированы**; ни одна задача реализации не отмечена завершённой. Приоритет P0 — blocking foundation/data safety; P1 — обязательные функции MVP. Ссылки REQ/AC раскрыты в [требованиях](../00-project/requirements.md) и [приёмке](../40-development-guidelines/testing.md).

| ID | Этап | Приоритет / статус | Зависимости | Требование | Результат и проверка |
|---|---|---|---|---|---|
| T-001 | E0 | P0 planned | — | REQ-012 | Зафиксировать build/smoke исходного app, вынести Domain и interfaces, fake adapter, tests; AC-012 |
| T-002 | E1 | P0 planned | T-001 | REQ-004,REQ-011 | Codable six-profile model, refs/revisions, atomic store/migrations/backup; AC-004,AC-011 |
| T-003 | E1 | P0 planned | T-002 | REQ-004,REQ-011 | Keychain references, export redaction, file permissions, sanitized logs and backup; AC-011 |
| T-004 | E1 | P0 planned | T-001,T-003 | REQ-001 | Local/SSH Transport, profiles, diagnostics, typed outcomes + separate nodes; AC-001 |
| T-005 | E2 | P1 planned | T-004 | REQ-002 | discover/install/probe side-by-side versions Mac/VPS, verified update/rollback; AC-002 |
| T-006 | E2 | P0 planned | T-003,T-005 | REQ-002,REQ-011 | config/remotes CRUD/auth/backup/restore, lock; AC-002,AC-011 |
| T-007 | E2 | P0 planned | T-005,T-006 | REQ-003 | Basic/Advanced/Expert, dynamic flags, compiler/consent/dry-run; AC-003 |
| T-008 | E2 | P0 planned | T-002,T-004,T-007 | REQ-005 | Job durable state/attempts and recovery, controls, scheduler locks; AC-005 |
| T-009 | E2 | P1 planned | T-008 | REQ-005 | DAG dependencies, priority/parallelism/retry gates and UI; AC-005 |
| T-010 | E2 | P1 planned | T-003,T-008 | REQ-006 | RC/streams, per-job telemetry/history/logs, bounded UI; AC-006 |
| T-011 | E2 | P0 planned | T-006,T-007,T-009,T-010 | REQ-007 | Plan graph + preview and staged transfer, partial/cleanup; AC-007 |
| T-012 | E3 | P1 planned | T-002,T-004,T-011 | REQ-008 | Workspace independent panes/tabs/views, bookmarks, search, cache invalidation; AC-008 |
| T-013 | E3 | P0 planned | T-004,T-006,T-011 | REQ-009 | FileEntry identity, backend capability, links/duplicates, safe file ops and conflicts; AC-009 |
| T-014 | E3 | P1 planned | T-012,T-013 | REQ-009 | DnD/file promises, batch rename/copy/move/delete, send Core; AC-009 |
| T-015 | E3 | P1 planned | T-012,T-013 | REQ-010 | Native media, bounded range, Quick Look, metadata, resource leases; AC-010 |
| T-016 | E3 | P1 planned | T-015 | REQ-008,REQ-010 | Persistent cache TTL/limits, cancellation, large-list benchmark; AC-008,AC-010 |
| T-017 | E4 | P0 planned | T-007,T-008,T-011,T-014,T-016 | REQ-001,REQ-003,REQ-005,REQ-007,REQ-009,REQ-011 | Security/fault scenarios, stale identity/destructive risk and actual failure injection; AC-001,AC-003,AC-005,AC-007,AC-009,AC-011 |
| T-018 | E4 | P0 planned | T-005,T-006,T-017 | REQ-001,REQ-002,REQ-007,REQ-009,REQ-010 | Test disposable endpoints; measured backend/version support and conditional traffic optimization; AC-001,AC-002,AC-007,AC-009,AC-010 |
| T-019 | E1 | P1 planned | T-002,T-003 | REQ-004,REQ-011 | Profile/Workspace CRUD, export/import, remap, backup restore UI; AC-004,AC-011 |
| T-020 | E4 | P0 planned | T-010,T-014,T-016,T-018,T-019 | REQ-012 | All AC regressions, build/release opens Mac, consistent version, docs migration & rollback; AC-012 |

Ordering E1 T-019 after T-003 (ID assigned later; no circular dependency). Dependency graph determines execution. Future tasks not decomposed until separate design; E5–E7 in [Roadmap](roadmap.md).
