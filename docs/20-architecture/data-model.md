---
title: "Модель локального состояния"
status: review
mvp: true
source: "../../.dep/.blueprint/30-architecture/data-model.md"
---

# Модель локального состояния

ADR-012: JSON/plist. AS-IS нет схем БД; ObservableObject fields, QueueJob/CloudEntry structs, AppStorage settings. Новые модели Codable. Источник истины — versioned durable state; внешний rclone config — источник remote credentials/config; FS/providers — источник file truth; cache не truth.

| Сущность | Ключевые поля (тип, обязательность) | Связи и жизненный цикл |
|---|---|---|
| StateEnvelope | schemaVersion:Int, revision:UInt64, updatedAt:Date, profiles:[Profile], jobs:[Job], plans:[Plan], bookmarks:[Bookmark], settings:Settings, interfacePreferences:[InterfacePreferences] | Один writer actor; whole-envelope atomic replace |
| Profile | id:UUID, kind:enum, name:String, revision:Int, createdAt/updatedAt:Date, archived:Bool, data:kind-specific Codable | 1..N references; validate graph; no dangling active refs |
| Connection/Rclone/Transfer/Filter/Task/Workspace | payloads в [profiles](../35-configuration/profiles.md) | Общие для GUI/CLI/TUI значения, ссылки на UUID, независимые функциональные ревизии |
| InterfacePreferences | profileID:UUID, interface:enum macGUI/tui/cli, appearance:InterfaceAppearance, interfaceOptions? | Необязательная запись на пару (profileID, interface); отсутствующая запись означает defaults. interfaceOptions допускает документированные исключения. Клон, архив, удаление и перенос учитывают связь с профилем. |
| Job | jobID:UUID, planID:UUID, specDigest:String, snapshot:CommandSpec, dependsOn:[UUID], priority:Int, state:enum, submittedAt:Date, startedAt?/finishedAt?, attempts:[AttemptSummary], outcome? | Immutable snapshot; dependsOn DAG; terminal history |
| AttemptSummary | attemptID:UUID, number:Int, state:enum, executorID, startedAt?/endedAt?, processRef?, exitCode?, certainty, error?, bytes?, logRef? | One job:N attempts, immutable terminal result; processRef not trusted alone after restart |
| RoutePlan | planID, nodes:[JobID], source:Endpoint, destinations:[Endpoint], stagingLease?, estimate?, policy, digest, approval? | Graph immutable after consent; changed plan = new digest |
| Bookmark | bookmarkID, title, endpoint, createdAt | Workspace optional refs, validate access when opening |
| Settings | maxConcurrent:Int, perExecutorLimit, retryPolicy, cacheLimits, retentionPolicy, lastWorkspaceID? | Defaults documented, validates ranges |
| CapabilitySnapshot | executorID/configRef/binaryFingerprint, timestamp, triStateMap | Transient cache invalidated by version/config/connection change |
| FileEntry / PaneState | qualified key, metadata, paneID, endpoint, query, generation, selectedKeys, history | Listings/cache ephemeral; only bookmarks, navigation preferences persisted |
| SecretRef | opaque identifier:String, kind:enum | Keychain stores bytes; JSON contains refs only |

Dates ISO-8601 UTC; bytes Int64 ≥ 0 or absent, durations seconds; unknown ≠ 0. UUID stable, revision increments on commit, paths case sensitivity determined by adapter, no unsafe normalization. Schema migration explicit and backup before transform; unsupported newer version opens read-only diagnostic.

## Layout
Base: ~/Library/Application Support/CloudRelay/ (owner access). state.v1.json = primary transaction (profiles/queue/refs/workspace), history/ per completed job and journal records, backups/ last-good + dated export, managed-rclone/ per version, runtime/ only owned job artifacts. Профильные блоки оформления хранятся в том же envelope. Preferences/plist обслуживает локальное состояние интерфейса вне профиля, например позицию окна текущей сессии. ~/Library/Caches/CloudRelay for disposable cache, ~/Library/Logs/CloudRelay for redacted logs. Earlier suggested profile folders may be export layout; single atomic envelope avoids multi-file partial commit. Existing ~/Library/Logs/RcloneMac read-only legacy import optional.

**Atomicity:** write temp in same dir with restrictive permissions → validate serialize/decode → flush/atomic replace → retain prior valid revision. Для одного локального хранилища GUI, CLI и TUI используют общие профили, очередь, историю и Keychain refs. Межпроцессная блокировка защищает транзакции, а владение планировщиком исключает двойной запуск job. При активном владельце другой интерфейс передаёт операцию владельцу, если поддержан локальный обмен. Иначе чтение доступно, а конфликтующая запись возвращает типизированное состояние занятости с явным следующим шагом. Точный механизм фиксируется в T-021; одновременно запущенные интерфейсы проходят AC-013. Before destructive job write durable intent; crash after process start but before handle persisted still unknown. History record committed before removing completed job from active state, idempotent by jobID; repair interrupted compaction. On corruption recover valid backup only after preview, never silent reset. Deletion of history/logs manual or configurable retention; default 90 days logs/history, 10 state backup versions; unknown/pending jobs and referenced active artifacts exempt. Settings never store copied passwords/tokens or key bytes.

**Ревизии профиля.** Общие настройки изменяют функциональную ревизию профиля. Сохранение InterfacePreferences изменяет ревизию envelope и сохраняет ревизию профиля, которую использует Core. Запись с устаревшей ревизией отклоняется до повторного чтения. Редактор повторно применяет только свою правку к актуальным данным, после разрешения конфликта при необходимости. Хранилище проверяет привязки, сохраняет неприменимые текущему интерфейсу блоки и обновляет связи при remap. Отсутствующие записи оформления при миграции получают defaults данного интерфейса. Перенос существующих настроек macOS возможен в блок macGUI с проверкой происхождения.

[Жизненный цикл](../20-features/tasks/README.md), [безопасность](security.md), [области настроек](../35-configuration/profiles.md).

## Пример формы сохранённого профиля (синтетический)

    {
      "id": "c54aa707-9976-4291-91f0-541bc87a0224",
      "kind": "transfer",
      "name": "Stable Drive",
      "revision": 1,
      "createdAt": "2026-12-20T00:00:00Z",
      "updatedAt": "2026-12-20T00:00:00Z",
      "archived": false,
      "data": {
        "transfers": 8, "checkers": 16,
        "internalRetries": 10,
        "flagEntries": [{"key": "--tpslimit", "value": "8"}]
      }
    }

Пример показывает форму Codable, не утверждает совместимость конкретного флага без probe. Required/optional определяется таблицей модели; неизвестные поля новой schemaVersion не должны удаляться при несовместимой записи.
