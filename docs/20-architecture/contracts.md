---
title: "Модули и публичные контракты"
status: review
mvp: true
source: "../../.dep/.blueprint/30-architecture/contracts.md"
---

# Модули и публичные контракты

Проектные Swift interfaces; конкретный синтаксис реализации уточняется при разработке без изменения поведения. Поток вызовов: GUI / CLI / TUI → общий слой прикладных операций → CoreEngine, ExplorerKit и MediaKit → адаптеры → Domain. Transport независим от интерфейсов. Actor для durable store, job scheduler и caches; per-request cancellation, generation token.

| Модуль | Вход → выход | Ошибки и гарантии |
|---|---|---|
| Domain | Endpoint, Profile, CommandSpec, Job, RoutePlan, FileEntry, CapabilitySnapshot → immutable Codable models | Единая identity, validation, no OS dependencies |
| Persistence | load(), transaction(expectedRevision, mutation), backup(), restore() → StateEnvelope / revision | Atomic commit, version check, preflight invariant, recovery при повреждении. Изменения общего профиля и блока интерфейса сохраняют соседние данные и используют правила [функциональных ревизий](data-model.md). |
| SecretStore | put/get/remove SecretRef → secret or authRequired | Keychain adapter, no logs/serialize. Удаление только если нет refs |
| Transport | probe(Connection), run(argv, streams), cancel(handle) → AsyncStream<ProcessEvent>, ProcessResult | Local/SSH adapter. Outcome definitive/unknown; separate stdin/out/err, temp resource leases |
| RcloneAdapter | discoverInstallations, probe(binary/config/host), remotes, mutateConfig, start(CommandSpec) → version/capabilities/result | Verify versions, backup before mutation; no external config overwrite |
| EndpointAdapter | list, stat, resolveLink, readRange, openRead, planMutation → FileEntry / link result / capability | FS vs provider semantics. Unsupported explicit; safe identity, stale handling |
| CommandCompiler | effective settings + operation + capabilities → validated CommandSpec and Risk | Reject invalid/reserved flags; no secret in preview |
| RoutePlanner | source, destinations, policy, capability snapshots → Plan or typed issue list | DAG, committed digest, traffic constraints, no execution side effects |
| JobEngine | enqueue(plan,consent), start/pause/resume/stop/retry, events(jobID), recover() → job state | Intent persisted, slot/concurrency/locks, attempt identity, no duplicate unknown |
| ExplorerKit | open/list/query/sort/select/tab/planOperations → PaneState/JobDraft | Pane independence, stale generation rejected, writes via JobEngine |
| MediaKit | thumbnail/preview/metadata(FileEntry,budget) → ResourceLease or placeholder | Limited bytes/time/disk; cancellation and cleanup |
| Прикладные операции | Типизированный запрос с параметрами, профиль/endpoint refs и согласие при необходимости → preview, данные операции или job ID; состояния и события по ID | Общие валидация, capability gating, redaction, ошибки и правила записи для всех интерфейсов |
| macOS GUI / CLI / TUI | UI action / argv пользователя / TUI action → прикладной запрос; результат → окно / стандартные потоки / терминальный экран | Ввод, представление, доступные действия и подтверждение конкретного плана. AppKit и терминальный ввод-вывод остаются на границах интерфейсов |

## Сквозные модели обмена

**Endpoint:** nodeRef, rcloneProfileRef? (для cloud), locatorKind localFS/remoteFS/rcloneRemote, absolute path or provider path, remoteName?, providerID?; qualified identity включает executor/config namespace. Path display не operation token.

**CapabilitySnapshot:** executorID, binaryFingerprint/version, configRef/revision, scope, fetchedAt, supported commands/flags/effects, transport/RC/range/serverSideCopy/links/trash/identity/permissions tri-state (yes/no/unknown). TTL/version change → refresh. Не преобразовывать unknown в yes.
**Профиль и представление:** Core разрешает общие варианты, эффективные значения и функциональные ревизии. Клиентский адаптер загружает по тому же ID настройки своего интерфейса для представления результата. [Правила настроек](../35-configuration/profiles.md).

**CommandSpec:** operation, executorRef, binary/configRef, ordered argv tokens, secret references for runtime injection only, source/destination endpoints, effective profile revisions, risk, preview, snapshotDigest. Consent binds digest + risk + scope + timestamp; change invalidates.
**ProcessEvent:** attemptID, monotonic sequence, timestamp, kind stdoutRedacted/stderrRedacted/progress/state; progress may be unknown. ProcessResult exitCode?, terminatedBy?, certainty, error?, verified postconditions. UI updates by immutable IDs, not selection.
**RoutePlan:** planID, nodes with explicit executor and command, edges dependencies, destinations, staging lease, traffic estimate and cleanup policy. Plan approval not authorization to mutate unrelated paths.
**FileEntry:** stable qualified itemKey, providerID?, path, name, kind file/folder/symlink/alias/shortcut/unknown, linkTarget?, resolutionState, size?/mtime?/version?, capabilities, sourceRevision. Mutations use identity preflight not only display path.
**Error:** code, scope (profile/endpoint/job/attempt/item), recoverability, message redacted, suggestedAction, outcomeCertainty (notStarted/definite/unknown). See [security](security.md).

## Сквозные потоки
1. Profile → Compiler → Plan → Consent → persistence intent → Transport start → events → postcondition → attempt outcome → dependent readiness.
2. Explorer read → endpoint adapter → cache/PaneState; mutation selection snapshot → Core plan → queue → progress/refresh relevant parent.
3. Recovery loads durable state before scheduling; recheck running IDs/identity and postconditions; unknown blocks. Future remote executor implements Transport/JobEngine boundary; protocol deferred.

[Модель](data-model.md), [профили](../35-configuration/profiles.md), [TODO](../../handbook/roadmap/mvp-backlog.md): T-001–T-017.
