---
title: "Реестр расхождений"
status: review
mvp: true
source: "../../.dep/.blueprint/90-context/project-context-spec.md"
---

# Реестр расхождений

Наблюдения ограничены чтением текущих исходников (см. [baseline](implementation-baseline.md)); не обозначают воспроизведённый runtime bug.

| ID | Цель / источник | Текущее наблюдение | Влияние / действие |
|---|---|---|---|
| DRIFT-001 | REQ-001,REQ-012 independent executors | Model/ExplorerIO single host, binary, connection | Нельзя независимо browse/run; T-001,T-004 |
| DRIFT-002 | REQ-002 versions/config/remotes manager | Engine only binary path/listremotes; no dedicated manager | T-005,T-006 |
| DRIFT-003 | REQ-003 versioned command compiler | Фиксированные Copy/Sync/Move, визуальные и ручные параметры rclone, исключения источника | T-007 |
| DRIFT-004 | REQ-004,REQ-011 durable profiles/secret refs | Сессионные поля Model. AppStorage хранит настройки Explorer и оформления Dashboard, включая ширину боковой панели. Общее хранилище профилей ADR-025 остаётся задачей. | T-002,T-003,T-019: общий профиль и привязанные блоки оформления по ADR-025 |
| DRIFT-005 | REQ-005,REQ-006 persistent multi-job | Model one Process, in-memory queue, removeFirst before start, termination auto-next | Crash loses state, no retry DAG; T-008,T-009,T-010 |
| DRIFT-006 | REQ-001,REQ-005 explicit unknown outcome | SSH stop/quit detects unconfirmed stop, termination handler uses exit status of process | No durable certainty model; T-004,T-008,T-017 |
| DRIFT-007 | REQ-007 route/stage/multi-destination | Engine both paths executed by same host; Explorer direct stream independent | Cross-host DAG absent; T-011 |
| DRIFT-008 | REQ-008 tabs/two panes/list/table/grid/gallery/filter | CloudBrowser single pane and list/grid, name filter, basic sorting | T-012 |
| DRIFT-009 | REQ-009 links and stable identity | CloudEntry no link/providerID fields, browse hides duplicate/invalid, symlink upload rejected | Missing link view & safe identity, no claim backend supports all; T-013 |
| DRIFT-010 | REQ-009 batch conflicts, queue, cross-pane | ExplorerState direct operations, reject name conflicts, same io, Drag internal defaults move | T-013,T-014,T-017 |
| DRIFT-011 | REQ-010 cache/media limits | ThumbnailStore memory cache and range; temporary copy Quick Look; no disk TTL/large consent demonstrated | T-015,T-016 |
| DRIFT-012 | REQ-012 build docs consistency | README v0.3 vs build.sh 0.4.0, one SPM target | T-001,T-020 |
| DRIFT-013 | REQ-011 redaction, backup and safe config management | No dedicated config/profile/secret store; engine raw logs, process arguments auth | Sensitive handling not verified, T-003,T-006,T-017 |
| DRIFT-014 | REQ-013, ADR-024: паритет GUI/CLI/TUI | Корневой SwiftPM target запускает GUI. Исторический Python CLI поставлялся отдельно | Спроектировать общий вход и подключать терминальные операции на E1–E3; T-021,T-022 |

Do not delete current baseline or claim existing features work from declaration. Establish tests before replacing modules. [TODO](../roadmap/mvp-backlog.md).

## Выбор папки назначения и SSH

**DRIFT-015** — REQ-001, REQ-007. Целевой квалифицированный Endpoint связывает путь с конкретным исполнителем. Текущий выбор **Mac folder** записывает путь Mac, сохраняя поле SSH host. При запуске с заполненным SSH host rclone интерпретирует путь на VPS. Пользователь может получить ошибку пути или запись на другой машине, если такой путь существует на VPS. Локальный выбор, отмена и Copy проверены в [T-001.05](../roadmap/stages/E0-baseline.md) без SSH; риск для заполненного SSH host не закрыт. Разрешение квалифицированных путей остаётся частью T-004 и T-011.

[Текущий сценарий](../../docs/reference/mac-folder-download.md) · [Целевой контракт маршрутов](../../docs/20-features/routing/README.md)
