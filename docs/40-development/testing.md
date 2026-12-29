---
title: "Стратегия тестов и приёмки"
status: review
mvp: true
source: "../../.dep/.blueprint/40-development-guidelines/testing.md"
---

# Стратегия тестов и приёмки

| ID | Требование | Проверка и измеримый результат |
|---|---|---|
| AC-001 | REQ-001 | Mac-only copy с VPS offline; два SSH profile, list distinct; lost auth/host key/connection → typed error, unknown после возможного start |
| AC-002 | REQ-002 | Side-by-side stable/beta fixture, select/update/rollback Mac+test VPS; rejected package или failed login не меняет предыдущий active config |
| AC-003 | REQ-003 | Table-driven argv with Unicode, quotes, flags/include/exclude; managed overrides fail, dry-run leaves files unchanged, consent digest invalidated |
| AC-004 | REQ-004 | Граф шести типов профилей, save/load, клон, архив, импорт и snapshot immutability. Один ID профиля во всех интерфейсах, общие подключения и видимость, отдельное оформление, fallback при несовместимости, сохранение независимых правок и привязок при экспорте/восстановлении. [Проверки профилей](../20-features/profiles/README.md). |
| AC-005 | REQ-005 | MaxConcurrent, locks, DAG, priority, crash at each start persistence point, recovery, unsafe repeat prohibited |
| AC-006 | REQ-006 | Simulated RC error vs exit, unknown total, per-job telemetry isolation, history/log reopen |
| AC-007 | REQ-007 | Multi-destination with staging fixture, one Mac upload measured via fake counters and real test route; single destination failure retains stage/source; unknown capability blocked |
| AC-008 | REQ-008 | Tabs/two panes preserve independent endpoint/selection/navigation; stale responses ignored; list/table/grid/gallery; filter/recursive search acceptance |
| AC-009 | REQ-009 | Copy/move/delete/batch rename/drag promise/queue; duplicate names, links/cycles, conflicts, malicious paths; mutations blocked without identity, partial report |
| AC-010 | REQ-010 | Supported photo/video/Quick Look, limited network read, disk quota, cancellation, unsupported format fallback, TTL invalidation |
| AC-011 | REQ-011 | Atomic state/restore tests under interrupted write; JSON export/log no secret fixtures; credentials only refs; backup config before change |
| AC-012 | REQ-012 | Swift test module boundaries; release build macOS minimum/target versions, clean local start, migration from existing app without altering external installations |
| AC-013 | REQ-013 | Матрица REQ-001–REQ-012 по GUI / CLI / TUI, общие fixtures и проверки пользовательских точек входа. Одинаковые план, результат, ошибки и условия подтверждения при одинаковом вводе и доступе. Доказать запуск CLI без GUI, работу TUI в псевдотерминале, совместимость общего состояния и единый выпуск артефактов. Сценарии и критерии в [контракте терминала](../50-terminal/shared-contract.md). |

## Layers
Unit: validators, route graph, dependency scheduling, model migrations, cache keys, risk, profile resolution. Fake adapters: deterministic event stream/process outcomes including lost SSH, RC errors, stale listings, conflicts. Integration: disposable local temporary fixtures, SSH sandbox/VPS, test credentials/test containers explicitly selected; real provider available only with opt-in and safe disposable paths. UI manual/automation: mouse/keyboard, native open/save panels, Quick Look, drag/drop, accessibility, light/dark, error/empty/loading. CLI integration: запуск без TTY с проверкой exit status, stdout/stderr, структурированного вывода и отказа без consent. TUI integration: псевдотерминал, клавиатурная навигация, изменение размера и восстановление состояния терминала при выходе. Перед релизом обязательны сборка на macOS и smoke всех трёх интерфейсов. No acceptance is closed now by documentation.

## Performance and quality gates (delegated targets, not measured)
10k synthetic listing: after fixture arrives, first visible rows within 500ms on reference Mac, scrolling interactive while thumbnails load; measure reference Mac OS/CPU and list size. Cancellation UI feedback ≤500ms, bounded memory by configured cache budgets; no main-thread blocking network/IO. Polling disabled on nonactive jobs, per-executor concurrency caps; full transfers stream through bounded buffers, no whole-file RAM. Thumbnail budget and stage free-space guard tested. Startup on 1k history/100 profiles ≤2s target on reference Mac; report actual measurement and adjust documented target only with evidence. Track bytes and latency, not provider speed promise.

Hard gate: no known data-loss/security regression, every AC passes required scope, external provider unsupported cases have explicit evidence/limitation, known failures listed in release notes. [TODO](../../handbook/roadmap/mvp-backlog.md).
