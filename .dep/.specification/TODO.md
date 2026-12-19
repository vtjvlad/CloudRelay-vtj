# TODO — рабочий чек-лист CloudRelay

**MVP Core + Explorer** · базовый снимок 84495d9 · 2026-12-20.

Легенда:
- [x] существующие пункты с ID B-XXX — **реализованы в исходниках AS-IS** (статически подтверждено; не обязательно покрывают весь целевой контракт и не обещают работоспособность в runtime).
- [ ] пункты T-XXX.NN — оставшиеся работы, включая доработку, регрессию и проверку.
- [ ] полный checkpoint закрывается только после закрытия всех относящихся задач и выполнения [AC](ACCEPTANCE.md).

Сохранены T-001–T-020, REQ-001–REQ-012 и AC-001–AC-012 из [Blueprint TODO](../.blueprint/80-roadmap/todo.md). Внутри checkpoint зависимости обязательны. Пункты B-XXX — дополнительная детализация, не новые требования. Кодовые доказательства приведены ссылками на файлы и символы.

## CP-00 — инвентаризация

- [x] **BASE-001** — сопоставить текущие исходники с Blueprint AS-IS, сохранить реализованные функции, разложить MVP по checkpoints; исходный Blueprint не изменять.
- [x] **CP-00** — статическая инвентаризация завершена.

## CP-01 — baseline и модульное основание

### T-001 — базовая сборка, регрессии, Domain
Приоритет P0 · Зависимости: — · REQ-012 · AC-012 · Статус: частично (AS-IS).

**Реализовано в исходниках**
- [x] B-001 — нативная SwiftUI/AppKit macOS app, WindowGroup + Dashboard, macOS 13+, SwiftPM executable target. [App.swift](../../Sources/RcloneMac/App.swift), [Package.swift](../../Package.swift).
- [x] B-002 — sidebar Transfer/Queue/Explorer/Logs/Settings, адаптивный light/dark интерфейс, оформление карточек и фиксированный bar действий. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [x] B-003 — shell сборки, packaging CloudRelay.app иконка, Info.plist, bundle ID и ad hoc codesign. [build.sh](../../build.sh).

**Осталось**
- [ ] T-001.01 — зафиксировать baseline compile / actual Mac smoke, OS/toolchain и доступные existing сценарии; использовать disposable local fixtures, не private configs.
- [ ] T-001.02 — добавить regression harness и fake adapters для process, listing, telemetry; baseline tests до рефакторинга.
- [ ] T-001.03 — выделить Domain targets, Endpoint/Profile/Job/RoutePlan/FileEntry/Capability/Error/Contracts; Codable + независимость от AppKit.
- [ ] T-001.04 — объявить SwiftPM modules/test targets, dependency injection и сборку с прежним RcloneMac app target; сохранить App/UI и packaging.
- [ ] T-001.05 — подтвердить compile и baseline smoke после выделения; записать известные runtime отклонения в PROGRESS.
- [ ] **CP-01** — T-001 закрыт, baseline regression и модули проверены.

## CP-02 — State, profiles и секреты

### T-002 — durable state и модель профилей
Приоритет P0 · Зависимости: T-001 · REQ-004,REQ-011 · AC-004,AC-011 · Статус: частично (модель параметров AS-IS).

- [x] B-004 — текущие параметры binary/source/destination/threads/checkers/host/flags/excludes/operation и QueueJob с UUID и снимком ряда параметров. [Engine.swift](../../Sources/RcloneMac/Engine.swift), Model/QueueJob.
- [x] B-005 — локальное сохранение режима и размера иконок Explorer через AppStorage. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift).
- [ ] T-002.01 — шесть Codable Profile payloads, UUID/revision/timestamps, graph references, immutable job snapshots, schemaVersion.
- [ ] T-002.02 — StateEnvelope и actor single-writer store: atomic temp/flush/replace, lock/revision check, corruption recovery.
- [ ] T-002.03 — backup/migrations/history journal, no silent reset, recovery interrupted write/compaction; existing UI prefs migrate read-only where possible.
- [ ] T-002.04 — profile validation, reference lifecycle/archive, defaults/override resolver; tests for stale/conflicting revision and invalid links.
- [ ] T-002.05 — AC-004/AC-011 persistence fixtures: save/load/restart, schema mismatch, backup restore, snapshot immutability.

### T-003 — Keychain, redaction, backup
Приоритет P0 · Зависимости: T-002 · REQ-004,REQ-011 · AC-011 · Статус: частично.

- [x] B-006 — engine создаёт отдельный UUID log и ограничивает POSIX permissions при создании папки/файла; это не redaction. [Engine.swift](../../Sources/RcloneMac/Engine.swift), start.
- [ ] T-003.01 — SecretStore protocol + Keychain adapter opaque refs; отсутствующий item typed authRequired.
- [ ] T-003.02 — гарантировать отсутствие plaintext secrets в persisted JSON/plist, export, previews и логах; redaction fixtures для tokens/URLs.
- [ ] T-003.03 — references на существующие SSH keys/rclone configs, а не их копии; private support/cache/runtime paths.
- [ ] T-003.04 — backup/restore interfaces с explicit action; retention and owned-only cleanup; tests against tampered state and secret export.

### T-019 — Profile/Workspace Manager UI
Приоритет P1 · Зависимости: T-002,T-003 · REQ-004,REQ-011 · AC-004,AC-011 · Статус: запланировано (настраиваемые поля есть, CRUD/persistence нет).

- [x] B-007 — текущий Settings UI для ручного выбора rclone binary и remotes; формы редактирования transfer options. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), [ArgumentEditor.swift](../../Sources/RcloneMac/ArgumentEditor.swift).
- [ ] T-019.01 — CRUD/clone/archive шести типов, отображение references/revision/effective value origins.
- [ ] T-019.02 — Workspace active profiles, saved tabs/bookmarks/settings; switch workspace без изменения running job.
- [ ] T-019.03 — import dry preview, conflict retain/remap/explicit replace, atomic graph import, backup; export default no secrets.
- [ ] T-019.04 — GUI restore/backup и ошибки missing profile/secret, migration/compatibility checks; AC-004/AC-011 UI smoke.
- [ ] **CP-02** — T-002,T-003,T-019 закрыты; storage/profile/security tests и evidence.

## CP-03 — Local/SSH transport

### T-004 — исполнители и диагностика
Приоритет P0 · Зависимости: T-001,T-003 · REQ-001 · AC-001 · Статус: частично.

- [x] B-008 — запуск локального rclone через Process с массивом аргументов. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), configure; [Engine.swift](../../Sources/RcloneMac/Engine.swift), start.
- [x] B-009 — SSH BatchMode, host alias/user@host, quoting аргументов и ExitOnForwardFailure; port forwarding loopback. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), configure.
- [x] B-010 — выбор Mac/VPS в transfer и Explorer, refresh remotes, очистка состояния при смене подключения. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift).
- [x] B-011 — раздельное чтение stdout/stderr для ExplorerIO, termination status/error, task cancellation. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), run.
- [ ] T-004.01 — Transport protocol + Local/SSH adapter от Domain; ProcessHandle/Result/Events, deterministic fakes, bounded read/stream.
- [ ] T-004.02 — scoped Connection profiles, multiple nodes and config bindings, independent Mac/SSH navigation and active jobs.
- [ ] T-004.03 — diagnostics DNS/timeout/host key/auth, executable/config/remotes; capability unknown gating, known host key verification, no auto fallback.
- [ ] T-004.04 — structured errors/certainty, cancel/stop acknowledgements; lost SSH before/after possible start test, no remote kill guarantee.
- [ ] T-004.05 — AC-001: Mac offline VPS unaffected, two fake/test node connection fixtures, Unicode/quotes/host option safety; real VPS smoke only if permitted.
- [ ] **CP-03** — T-004 закрыт; adapters независимы, ошибки и cancellation проверены.

## CP-04 — менеджер rclone

### T-005 — версии, install/update/rollback, capability probe
Приоритет P1 · Зависимости: T-004 · REQ-002 · AC-002 · Статус: частично.

- [x] B-012 — поиск типичных путей rclone (/opt/homebrew/bin, /usr/local/bin, /opt/local/bin), ручной executable path и picker. [Engine.swift](../../Sources/RcloneMac/Engine.swift), [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [ ] T-005.01 — per-node registry external/managed binaries, version/platform/channel/fingerprint; discover local and SSH.
- [ ] T-005.02 — capability probe command/global/backend flags, RC/range/link/id/etc., tri-state and invalidation by version/config.
- [ ] T-005.03 — verified stable/beta release selection, source/checksum validation, user-level side-by-side install Mac/VPS; no sudo or overwrite.
- [ ] T-005.04 — update install beside → probe → explicit profile switch; rollback/delete guards for referenced versions, failed update preserves active.
- [ ] T-005.05 — Rclone Manager UI and fixtures for two versions/version mismatch/failed install; actual test matrix at CP-10.

### T-006 — config, remotes и auth
Приоритет P0 · Зависимости: T-003,T-005 · REQ-002,REQ-011 · AC-002,AC-011 · Статус: частично.

- [x] B-013 — rclone listremotes refresh для выбранного local/SSH, показ remote menu, списков и ошибки refresh. [Engine.swift](../../Sources/RcloneMac/Engine.swift), refresh; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [ ] T-006.01 — config reference (external/managed) на выбранном node/version, read/test/list scoped per profile.
- [ ] T-006.02 — remotes create/edit/delete/reconnect через поддерживаемые interfaces; interactive/manual auth/2FA/cancel, authRequired.
- [ ] T-006.03 — backup before mutate, per-config lock, revision/mtime drift detection, explicit restore, no silent overwrite.
- [ ] T-006.04 — UI config/remotes, remote auth and reconnect, redacted events; isolation tests and failed auth retains previous working config.
- [ ] **CP-04** — T-005,T-006 закрыты на fixtures; actual provider/SSH matrix остаётся CP-10.

## CP-05 — команды и безопасный запуск

### T-007 — CommandCompiler + Basic/Advanced/Expert
Приоритет P0 · Зависимости: T-005,T-006 · REQ-003 · AC-003 · Статус: частично.

- [x] B-014 — графические формы copy/sync/move, source/destination fields, local source picker (только Mac), remote menus. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [x] B-015 — transfers/checkers, retries=10 в сборке команды, dry run. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../Sources/RcloneMac/Engine.swift).
- [x] B-016 — advanced extra flags построчно, long flag с attached value, blocked managed prefixes, exclude patterns. [ArgumentEditor.swift](../../Sources/RcloneMac/ArgumentEditor.swift), transferArguments.
- [x] B-017 — presets Node modules/macOS metadata/Git/Stable Drive/Fast list, clear. [ArgumentEditor.swift](../../Sources/RcloneMac/ArgumentEditor.swift).
- [x] B-018 — базовая проверка пустых/одинаковых endpoints и предупреждение/confirmation sync/move; dry-run skips destructive confirmation; ограничения queue copy/dry-run. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../Sources/RcloneMac/Engine.swift).
- [ ] T-007.01 — version-aware command catalog, basic forms bisync/check/mkdir/delete/deletefile/copyto/moveto/list/size и прочие поддерживаемые; explicit capability fallback.
- [ ] T-007.02 — Advanced dynamic global/command/backend flags + ordered filters, effective profiles validation/arity/options; unknown/restricted flagged.
- [ ] T-007.03 — Expert argv constructor and redacted CLI preview/console, no arbitrary shell; interactive/mount unsupported state or controlled mode according to capability.
- [ ] T-007.04 — compile immutable CommandSpec with executor/config/revisions/risk/digest, confirmation bound to digest, root destructive explicit path confirm.
- [ ] T-007.05 — tests literal paths/Unicode/quotes, filters, reserved flag override, unsupported option, dry-run unchanged, stale digest invalidation (AC-003).
- [ ] **CP-05** — T-007 закрыт; Basic/Advanced/Expert работают через compiler, regression retained.

## CP-06 — очередь и мониторинг

### T-008 — persistent JobEngine
Приоритет P0 · Зависимости: T-002,T-004,T-007 · REQ-005 · AC-005 · Статус: частично.

- [x] B-019 — фактический запуск rclone Process с termination handler и состояниями Ready/Transferring/Completed/Failed/Stopped. [Engine.swift](../../Sources/RcloneMac/Engine.swift), start.
- [x] B-020 — in-memory QueueJob/add/remove/run next, UI queue, сохранение ряда полей/extra flags в job. [Engine.swift](../../Sources/RcloneMac/Engine.swift), enqueue/next; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), queueView.
- [x] B-021 — Start/Stop, interrupt local, RC quit remote, сообщения об отказе/неподтверждённом remote stop, confirmation остановки. [Engine.swift](../../Sources/RcloneMac/Engine.swift), stop; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [x] B-022 — локальная Pause/Resume SIGSTOP/SIGCONT; кнопка недоступна для SSH. [Engine.swift](../../Sources/RcloneMac/Engine.swift), togglePause; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [ ] T-008.01 — durable Job/Attempt state machine, valid transitions, immutable snapshot, persist start intent before process run.
- [ ] T-008.02 — scheduler slots/locks for mutating overlapping endpoints/config; active state recovery with unknownOutcome and safety lock.
- [ ] T-008.03 — UI controls and capability gating, request vs acknowledgement, stop/paused outcomes; restart creates separate attempt.
- [ ] T-008.04 — persist queue across restart/crash; recovery/manual resolution, no blind replay, app exit guard and flush.
- [ ] T-008.05 — failure injection at every persistence/start boundary, cancellation and recovery tests; AC-005.

### T-009 — параллелизм, приоритеты, DAG, retries
Приоритет P1 · Зависимости: T-008 · REQ-005 · AC-005 · Статус: частично.

- [x] B-023 — последовательная очередь FIFO, auto-next после успешного завершения, остановка автоочереди при failure/stop. [Engine.swift](../../Sources/RcloneMac/Engine.swift), next/start terminationHandler.
- [ ] T-009.01 — configurable global/per-executor concurrency, priorities + FIFO ties, scheduling fairness and locks.
- [ ] T-009.02 — dependency DAG validation; ready after success, blocked on failed/cancelled/unknown; UI dependency and reorder actions.
- [ ] T-009.03 — retry policy/backoff/attempt counters for safe transient, explicit manual replan for destructive/unknown.
- [ ] T-009.04 — AC-005 scheduling fixtures (priority, limits, races, cycles, interrupted dependency, retry).

### T-010 — мониторинг, история, логи
Приоритет P1 · Зависимости: T-003,T-008 · REQ-006 · AC-006 · Статус: частично.

- [x] B-024 — RC core/stats polling 0.5s, random loopback port и auth token, Stats/Transfer JSON decode. [Engine.swift](../../Sources/RcloneMac/Engine.swift), start/poll.
- [x] B-025 — общий progress/bytes/speed/ETA, files/errors metrics, throughput chart, peak, bounded 120 samples. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), progressView; [Engine.swift](../../Sources/RcloneMac/Engine.swift).
- [x] B-026 — per-file progress, size/bytes/speed, активные файлы; duration formatting. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), activeFiles/duration.
- [x] B-027 — изменение bandwidth у активной задачи через RC bwlimit. [Engine.swift](../../Sources/RcloneMac/Engine.swift), setLimit; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [x] B-028 — per-run log файл, bounded tail 16k, Logs UI, refresh/copy. [Engine.swift](../../Sources/RcloneMac/Engine.swift), readLog; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), logView.
- [ ] T-010.01 — per-attempt RC client/token/port, per-job isolated events, polling only active, failure separate from outcome, no false 100%.
- [ ] T-010.02 — persistent history (timestamps, attempts, stats, reason, redacted log refs) and partial outcome, history UI/reopen.
- [ ] T-010.03 — per-job/per-file activity, aggregate progress unknown, bandwidth controls gated by capability, log redaction/tail/retention.
- [ ] T-010.04 — AC-006 simulated telemetry timeouts/unknown totals, multiple jobs, terminal exit/history across restart.
- [ ] **CP-06** — T-008,T-009,T-010 закрыты; crash/retry/job-state and telemetry tests passed in scope.

## CP-07 — маршрутизация

### T-011 — RoutePlanner и multi-destination
Приоритет P0 · Зависимости: T-006,T-007,T-009,T-010 · REQ-007 · AC-007 · Статус: частично (direct execution primitives).

- [x] B-029 — ручной выбор узла и source/destination для прямого rclone transfer на одном executor. [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift), [Engine.swift](../../Sources/RcloneMac/Engine.swift).
- [x] B-030 — stream через SSH/rclone: cat download, rcat upload в собственный temp object и moveto; local folder/file copy; размеры скачивания проверяются. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), download/upload.
- [ ] T-011.01 — capability-based route planner manual/auto, evaluate same-node/cross-node/direct/stage options, typed endpoints, no implicit fallback.
- [ ] T-011.02 — plan DAG with per-step executor, traffic estimate (unknown explicit), preview/manual override, stage capacity and consent.
- [ ] T-011.03 — multi-destination staged upload fan-out via dependencies, verify size/checksum when comparable; track destination results.
- [ ] T-011.04 — cleanup own stage after verified all-success and policy; partial/unknown retains stage/source, retry missing target only; move source deletion separately confirmed.
- [ ] T-011.05 — AC-007 fixture: one upload with two destinations, failed branch, unknown capabilities, reject cycles/equal endpoints/stage conflicts, measure bytes.
- [ ] **CP-07** — T-011 закрыт; route DAG, preview и partial cleanup подтверждены на fixtures.

## CP-08 — Explorer

### T-012 — навигация, панели, вкладки и виды
Приоритет P1 · Зависимости: T-002,T-004,T-011 · REQ-008 · AC-008 · Статус: частично.

- [x] B-031 — Explorer sidebar My Mac/VPS/root/remotes, address/path, breadcrumb, back/forward/up, reload/refresh. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), toolbar/sidebar/footer; [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift), navigate.
- [x] B-032 — list и grid tiles, columns Name/Modified/Size, sort ascending/descending, name substring search, icon-size prefs. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift).
- [x] B-033 — multi-selection Cmd/Shift, select all, history/forward, copy path; keyboard shortcuts and context menus. [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift), select; [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), commands/shortcuts.
- [x] B-034 — empty/loading/error states, retry, progress activity, cancel и generation guard против устаревших результатов. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), contents/footer; [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift), perform/reset.
- [ ] T-012.01 — PaneState per Endpoint/generation/query/sort/history/selection, multiple independent nodes and workspace tabs.
- [ ] T-012.02 — dual pane + 4 views (list/table/grid/gallery), bookmarks and restored workspace, native keyboard/menus.
- [ ] T-012.03 — расширенный поиск/фильтры по extension/size/date/type, explicit recursive search, sorting/selection identity.
- [ ] T-012.04 — cached/stale listing indicator, invalidation hooks, independent views while job runs; regression of prior navigation.
- [ ] T-012.05 — AC-008 fixtures for independent tabs/two panes, stale responses, search/view/restore states.

### T-013 — identity, ссылки, конфликты и файловые операции
Приоритет P0 · Зависимости: T-004,T-006,T-011 · REQ-009 · AC-009 · Статус: частично.

- [x] B-035 — lsjson decode/list/recurse, CloudEntry name/path/dir/size/mtime/MimeType; path composition. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), readEntries/list; [Engine.swift](../../Sources/RcloneMac/Engine.swift), CloudEntry.
- [x] B-036 — проверка validName, ambiguous source/path и duplicates, UI hidden-item count; **текущее поведение скрывает неоднозначные элементы, не целевое отображение ссылок**. [ExplorerIO.swift](../../Sources/RcloneMac/ExplorerIO.swift), browse/checkSource/list; [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift).
- [x] B-037 — создание директории и rename, проверка конфликта текущего имени/повторная проверка source при mutation. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), applyName.
- [x] B-038 — удаление file/folder (deletefile/purge), confirmation recursive scope, source preflight. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), askDelete/remove.
- [x] B-039 — внутренний Copy/Cut/Paste через clipboard и copy/copyto/moveto, отказ при существующем target, защита переноса папки в свое поддерево по path. [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift), transfer/checkDestination.
- [ ] T-013.01 — FileEntry qualified identity/providerID, backend capability, duplicate/invalid records visible read-only when unsafe; fresh pre-mutation identity.
- [ ] T-013.02 — local symlink/Finder alias/cloud shortcut displayed and open target, broken/cycle/depth detection, link-as-link or explicit follow/skip, no target delete.
- [ ] T-013.03 — unified file operation planner copy/move/rename/mkdir/delete/upload/download, permissions, safe staged commit where possible.
- [ ] T-013.04 — Skip(default), Replace(explicit), Keep both(unique), separate folder merge preview, revalidate target; root delete and trash capability.
- [ ] T-013.05 — AC-009 duplicate paths, malicious path/link traversal, symlink/alias open, collision and stale source fixtures.

### T-014 — drag & drop, batch и Core integration
Приоритет P1 · Зависимости: T-012,T-013 · REQ-009 · AC-009 · Статус: частично.

- [x] B-040 — native open dialogs select upload files/folders, destination Mac folder, multi-upload/download loop with status and cancel; remote download uses local staging. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), upload/download; [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift).
- [x] B-041 — Finder → Explorer upload via file URL drops, Explorer → Finder NSFilePromiseProvider download, internal drag between Explorer rows. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), onDrop; [ExplorerDrag.swift](../../Sources/RcloneMac/ExplorerDrag.swift).
- [x] B-042 — использование файла/папки Explorer как Transfer Source/Destination, навигация на transfer page. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), commands; [Dashboard.swift](../../Sources/RcloneMac/Dashboard.swift).
- [ ] T-014.01 — cross-pane and cross-node DnD/file promises through typed intents, copy default and move explicit; preserve native Finder integration.
- [ ] T-014.02 — batch rename preview/cycle handling, mass actions with per-item results, partial failure/cancellation.
- [ ] T-014.03 — send Explorer operation to Core RoutePlan/queue, progress/lock integration, affected panes refresh and cache invalidation; no unmanaged parallel path.
- [ ] T-014.04 — AC-009 integration for Mac/Finder/VPS/cloud routes, batch conflicts, double-check destination, partial outcome.
- [ ] **CP-08** — T-012,T-013,T-014 закрыты; complete Explorer functional and safety fixtures passed.

## CP-09 — Media и cache

### T-015 — native thumbnails, metadata, Quick Look
Приоритет P1 · Зависимости: T-012,T-013 · REQ-010 · AC-010 · Статус: частично.

- [x] B-043 — определение типов фото/видео через UTType/MIME/extension, системные file icons и video badge. [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift), CloudEntry/ExplorerIcon.
- [x] B-044 — локальные фото thumbnails ImageIO и видео AVFoundation, optional ffmpeg fallback; generation max 320px. [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift), ThumbnailStore.generate.
- [x] B-045 — remote limited cat reads (фото 16 MiB, видео head 4 MiB + tail до 1 MiB), sparse file и decoding fallback. [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift).
- [x] B-046 — Quick Look в Explorer (Space/double-click/open), temporaryCopy и preview cleanup при закрытии/смене состояния. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), quickLookPreview/open; [ExplorerState.swift](../../Sources/RcloneMac/ExplorerState.swift), preview/clearPreview; [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift), temporaryCopy.
- [ ] T-015.01 — extract MediaKit services, qualified identity/version cache key, resource lease, native local preview without unnecessary copy.
- [ ] T-015.02 — capability-gated bounded remote range/thumbnail generation, cancellation, placeholder/codec failure, optional ffmpeg controls.
- [ ] T-015.03 — Quick Look remote only with quota/free-space and large/unknown consent, private temp and owned cleanup on close/restart.
- [ ] T-015.04 — metadata service name/type/bytes/mtime and available media/EXIF-on-request, no full auto-download for metadata.
- [ ] T-015.05 — AC-010 local photos/videos, remote supported fixtures, unsupported/range failure, preview cancel/error.

### T-016 — cache / scalability
Приоритет P1 · Зависимости: T-015 · REQ-008,REQ-010 · AC-008,AC-010 · Статус: частично.

- [x] B-047 — thumbnail actor NSCache 64 MiB, ограничение 3 concurrent, cache key host/binary/path/mtime/size, cancellation check. [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift), ThumbnailStore/ExplorerItem.
- [x] B-048 — lazy list/grid и task по icon key с placeholder и отбрасыванием отменённых thumbnails. [CloudBrowser.swift](../../Sources/RcloneMac/CloudBrowser.swift), contents; [ExplorerMedia.swift](../../Sources/RcloneMac/ExplorerMedia.swift), ExplorerIcon.
- [ ] T-016.01 — persistent disk thumbnail cache LRU (512 MiB default) and bounded private temp preview cap (2 GiB), quota checks.
- [ ] T-016.02 — listing cache TTL 30s default, stale indicator, parent/identity invalidation on mutation, workspace isolation.
- [ ] T-016.03 — near-visible prefetch, bounded resource usage and cancellation, no whole-file RAM, cleanup owned only.
- [ ] T-016.04 — benchmark 10k listing first rows, responsiveness ≤500ms target and startup 1k history/100 profiles ≤2s target; report hardware/OS/values, AC-008/AC-010.
- [ ] **CP-09** — T-015,T-016 закрыты; budgets, cache rules и измеренные результаты documented.

## CP-10 — hardening, реальная проверка и выпуск

### T-017 — security, failure injection и regression
Приоритет P0 · Зависимости: T-007,T-008,T-011,T-014,T-016 · REQ-001,REQ-003,REQ-005,REQ-007,REQ-009,REQ-011 · AC-001,AC-003,AC-005,AC-007,AC-009,AC-011 · Статус: запланировано.

- [ ] T-017.01 — contract review: identity/paths/host/argv, rc/auth/connect, destructive digest, credentials/log redaction; проверять реальные реализации, не только spec.
- [ ] T-017.02 — failure injection: persisted intent vs process start, lost SSH/RC, partial routes, stage cleanup, corruption/import/stale data.
- [ ] T-017.03 — destructive dry-run and identity/precondition fixtures, root delete confirmation, safe retry/no overwrite, no source loss.
- [ ] T-017.04 — полный regression suite Core/Explorer/Media, no known security/data-loss regression; results in PROGRESS.

### T-018 — runtime matrix
Приоритет P0 · Зависимости: T-005,T-006,T-017 · REQ-001,REQ-002,REQ-007,REQ-009,REQ-010 · AC-001,AC-002,AC-007,AC-009,AC-010 · Статус: запланировано.

- [ ] T-018.01 — проверить actual Mac binaries stable/beta and configured test versions; version probe/flags, update/rollback/auth.
- [ ] T-018.02 — согласованный disposable VPS/test remote fixtures, SSH availability and independent profiles, copy/download/upload (no user private paths).
- [ ] T-018.03 — provider capability matrix links/duplicate identity/trash/media/range/server-side, explicit unsupported/unknown; record limitations.
- [ ] T-018.04 — actual staged multi-destination supported route, measured data leaving Mac, partial/unknown verification and cleanup policy.
- [ ] T-018.05 — если test access отсутствует, пометить real integration blocked, не выдавать fake tests за runtime pass.

### T-020 — сборка, миграция, выпуск
Приоритет P0 · Зависимости: T-010,T-014,T-016,T-018,T-019 · REQ-012 · AC-012 · Статус: частично (packaging уже существует, target release не проверен).

- [ ] T-020.01 — единый release version source; README/build Info.plist consistency, packaging existing bundle ID, no automatic /Applications overwrite.
- [ ] T-020.02 — Swift test + release build на поддерживаемом macOS, открыть итоговый .app и пройти local-only smoke; test accessibility/light/dark.
- [ ] T-020.03 — migration/backup/rollback на копии реального формата данных, legacy compatibility, unchanged external rclone/SSH configs.
- [ ] T-020.04 — all AC-001–AC-012 evidence, known limits and release notes; doc/user instructions, final artifact/version.
- [ ] T-020.05 — gate review: отсутствуют известные data-loss/security regressions, unresolved required AC blocks release.
- [ ] **CP-10** — T-017,T-018,T-020 закрыты; MVP accepted for release.

## После MVP — не блокирует текущий релиз
- [ ] FUT-001 — Worker (independent execution, protocol, reconnect/recovery); отдельная спецификация.
- [ ] FUT-002 — Orchestrator (distributed scheduling/automation) после Worker.
- [ ] FUT-003 — optional Server/central API, public/multi-user modes, ACL/tenancy и deployment.
