# Рабочая спецификация CloudRelay MVP

## 1. Назначение и границы

CloudRelay — нативное персональное приложение macOS для управления rclone, файловыми ресурсами Mac/VPS/cloud и составными маршрутами передачи. Первый релиз: **Core + Explorer**. Swift, SwiftUI/AppKit, macOS 13+, SwiftPM, rclone CLI/RC, OpenSSH, JSON/plist и Keychain.

Обязательные функции не зависят от наличия центрального сервера. Пользователь работает со своими существующими remotes и SSH; менять внешние установки и конфигурации автоматически нельзя. Worker, Orchestrator, Server, публичный и многопользовательский режимы, календарная автоматизация — после MVP. Нет гарантии remote detached исполнения после отключения Mac до отдельного Worker.

Нормативный источник: [цели и границы](../.blueprint/00-project/scope.md), [каталог REQ](../.blueprint/00-project/requirements.md), [ADR](../.blueprint/70-adr/README.md).

## 2. Функциональные блоки

| Блок | Результат релиза | AS-IS / реализация |
|---|---|---|
| REQ-001 Local/SSH | Независимые Mac и несколько VPS, diagnostics/capability, корректные ошибки, явный выбор executor | Базовый Process/SSH уже есть; модульная независимость и certainty требуют реализации. T-004,T-008 |
| REQ-002 Rclone Manager | Несколько stable/beta версий, конфиги/remotes/auth, verified install/update/rollback на Mac/VPS | Выбор binary и listremotes есть; полноценного manager нет. T-005,T-006 |
| REQ-003 Команды | Basic формы, Advanced динамические flags/filters, Expert argv/editor/console/preview; риск, dry run, consent | Copy/sync/move, flags/excludes, confirmation есть. T-007,T-017 |
| REQ-004 Профили | Connection/Rclone/Transfer/Filter/Task/Workspace, ссылки, revision, import/export/backup | Отдельные поля Model и UI prefs, полноценного registry нет. T-002,T-003,T-019 |
| REQ-005 Очередь | Durable очередь, concurrency/priority/DAG, pause/resume/stop/restart, retry/recovery, locks | Session queue и single Process, local pause, stop, auto-next есть. T-008,T-009 |
| REQ-006 Мониторинг | Per-job/per-file telemetry, history, logs, unknown stats отделены от результата | RC polling, throughput, ETA, files, log tail есть. T-010 |
| REQ-007 Маршруты | Manual/auto executor, preview, staged multi-destination DAG, traffic estimate и cleanup | Один host на transfer и прямые local/SSH streams. T-011 |
| REQ-008 Explorer UI | Независимые вкладки/две панели, 4 представления, bookmarks, history, расширенный поиск | Одна панель, list/grid, history, name filter и sort. T-012,T-016 |
| REQ-009 Explorer operations | Copy/move/rename/delete/mkdir, batch, DnD Finder/межпанельный, aliases/symlink/shortcut, conflicts, очередь Core | Основные действия, file promises и checks уже есть; links/duplicate identity, batch rename, routes отсутствуют или неполны. T-013,T-014 |
| REQ-010 Media | Thumbnails фото/видео, Quick Look, metadata, bounded cache/partial reads | NSCache/range thumbnails, Quick Look temp copy, optional ffmpeg уже есть. T-015,T-016 |
| REQ-011 Data & security | Atomic JSON state, Keychain refs, backups, export без secrets, безопасная обработка destructive операций | Только UI prefs, логи и базовые safeguards; полный contract не реализован. T-002,T-003,T-006,T-017,T-019 |
| REQ-012 Architecture/release | Swift modules, dependency injection, проверенный release, миграция без разрушения внешних config | Один target, SwiftUI app и build.sh уже есть. T-001,T-020 |

Детальная семантика возможностей: [исполнение](../.blueprint/20-features/execution.md), [rclone-manager](../.blueprint/20-features/rclone-manager.md), [команды](../.blueprint/20-features/commands.md), [профили](../.blueprint/20-features/profiles.md), [задачи](../.blueprint/20-features/tasks.md), [маршруты](../.blueprint/20-features/routing.md), [Explorer](../.blueprint/20-features/explorer.md), [медиа](../.blueprint/20-features/media.md).

## 3. Контракты, по которым писать код

| API/модель | Обязательное поведение |
|---|---|
| Endpoint | nodeRef, locatorKind, qualified path, config/remote ref, providerID?; identity включает namespace узла и config. Не использовать отображаемый path как глобальный ID |
| CapabilitySnapshot | version/fingerprint, узел, config revision, fetchedAt, commands/flags/features yes/no/unknown; unknown не равно yes |
| Profile | UUID, kind, name, revision, timestamps, payload, archived; refs validated; immutable Job snapshot |
| CommandSpec | executable/config refs, ordered argv, operation, endpoints, effective profile revisions, risk, redacted preview, digest; no shell, no arbitrary flag override |
| RoutePlan | source, 1..N destinations, explicit executor per step, acyclic dependencies, traffic estimate, stage lease, cleanup policy, approval digest |
| Job / Attempt | stable UUID, plan/spec snapshot, dependency IDs, priority, outcome certainty, separate attempts, telemetry/events, log refs |
| FileEntry / PaneState | qualified identity, providerID?, kind/link resolution, size?/mtime?/version?, capabilities; pane own endpoint/generation/history/selection |
| Error / ProcessResult | typed code, scope, recoverability, sanitized message, outcome certainty, exitCode?; explicit unknown outcome |

Утверждённые интерфейсы: [контракты модулей](../.blueprint/30-architecture/contracts.md). Доменные типы не импортируют AppKit, транспорт не зависит от UI. UI не формирует команду shell. CoreEngine владеет задачами и изменяющими операции; Explorer вызывает его через API.

## 4. Профили и данные

| Тип | Содержимое и связи |
|---|---|
| Connection | Local или SSH, alias/host/port/user, identity/secret refs, diagnostics |
| Rclone | Connection ref, выбранный executable/version/channel, config ref, capabilities |
| Transfer | threads/checkers/retries/bandwidth/tpslimit/chunkSize, command/backend flags |
| Filter | Упорядоченные include/exclude/filter правила и optional filter file ref |
| Task | operation, endpoints, refs Transfer/Filter/Rclone/Connection, overrides, route/conflict/dryRun/priority |
| Workspace | Active defaults, tabs, bookmark refs, pane layout, UI preferences |

Приоритет: app defaults → Workspace → выбранный профиль → Task → явный one-run override. Managed safety/config/RC constraints не переопределяются. Scalar заменяется, filter order сохраняется; effective values показывают происхождение. Изменение Profile не меняет уже поставленный Job.

JSON envelope schemaVersion/revision — атомарный single-writer store; backup before migration, corruption recovery без silent reset; history records idempotent by jobID; неизвестный schemaVersion — read-only. plist только для UI. Секреты CloudRelay — Keychain с opaque refs, external rclone.conf/SSH keys не копировать в JSON. Export без secrets, импорт dry preview/remap/explicit replace + backup.

Directories: Application Support/CloudRelay (state, versions, backups, history, owned runtime), Caches/CloudRelay, Logs/CloudRelay. Не изменять legacy логи/конфиги без явного действия.

Схемы и правила: [данные](../.blueprint/30-architecture/data-model.md), [профили](../.blueprint/35-configurations/profiles.md), [defaults](../.blueprint/35-configurations/defaults.md).

## 5. Основные сценарии и инварианты

**Transfer:** выбрать endpoints + профили → probe/validate → preview argv и маршрут → risk/confirmation при необходимости → durable intent → executor → events → verified outcome → история. Диагностика SSH не блокирует независимый Mac. Dry run — отдельный non-mutating результат, не успех real copy.

**Queue:** queued/waitingDependencies/ready → starting → running; дополнительные pauseRequested/paused, stopRequested, retryWaiting, blocked, recovery; терминальные succeeded/failed/cancelled/unknownOutcome. Проверенное окончание + постусловия определяют success. После crash active attempt восстанавливается по доказательствам, иначе unknownOutcome; не повторять вслепую. Pause/stop request не равен подтверждению; concurrency default=1, locks пересекающихся mutating endpoints, DAG без циклов. Auto retries только доказанно безопасные transient, не destructive/unknown.

**Route:** совместимые nodes/capabilities → safe plan → preview и ручной override → direct либо job-scoped approved stage. Multi-destination — один допустимый upload, затем отдельные copy steps. Staging cleanup только после подтверждённого успеха required destinations и принятой политики, unknown/partial оставляет stage/source. Не обещать универсальный server-side copy, трафик один раз или независимость после закрытия Mac.

**Explorer:** каждый pane independently navigates → listing/identity/capabilities → preview operation/resolve conflict → Core submit → outcome/progress → invalidate affected cache. Skip default, Replace explicit, Keep both unique name; source/path checks before mutation. Duplicate/invalid path entries видимы, read-only если ambiguous. Symlink/alias/shortcut имеют отдельный kind, resolution/broken; copy/delete не follow target по умолчанию, bounded resolution depth 16. Batch partial report, Finder file promises, cross-pane drag copy default, move explicit.

**Media:** lazy thumbnails только видимых/near-visible items; native image/video decoders, optional ffmpeg, bounded bytes/concurrency, generic icon при недоступности, Quick Look remote private temp with quota/large consent/cancel. Cache keys include endpoint/version/identity; stale listing visible, mutation fresh check; owned-only cleanup.

## 6. Безопасность и эксплуатация

- Local/SSH adapter использует аргументы как данные; verify host key, loopback RC per-attempt auth, no auto sudo, no secret logs.
- Перед изменение config — явная команда, backup, lock, external drift check. Versions side-by-side, verified package, fail preserves active, rollback explicit.
- Destructive commands/unknown effects: scope preview, risk и consent digest, dry-run при поддержке; root purge отдельное текстовое подтверждение. Не удалять цель ссылки молча.
- Временные файлы private, stage leases, checksums/size при поддержке. Не удалять чужие файлы, не обещать rollback без доказательства.
- Ошибки validation/auth/permission/host key/connection/capability/out-of-space/identity/conflict/cancel/unknown разделяются.
- Измеряемые цели из Blueprint: 10k listing first rows ≤500ms после fixture arrival, cancellation feedback ≤500ms, startup 1k history/100 profiles ≤2s на reference Mac; это цели, не фактические измерения.
- Defaults и budgets сохраняются из [Blueprint](../.blueprint/35-configurations/defaults.md), изменение значимых правил фиксировать отдельно.

Полная политика: [security](../.blueprint/30-architecture/security.md). Приёмка: [ACCEPTANCE.md](ACCEPTANCE.md). Выполнение: [TODO.md](TODO.md), [CHECKPOINTS.md](CHECKPOINTS.md).
