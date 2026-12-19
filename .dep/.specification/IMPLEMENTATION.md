# План реализации и устройство исходников

## 1. Базовая стратегия

Не создавать второе приложение с нуля. Текущие Sources/RcloneMac (9 Swift files) — baseline; исходный корневой Package.swift и build.sh обеспечивают текущий вариант сборки. Переход инкрементальный: сначала regression harness, затем выделение Domain/Transport/Persistence/Core и перенос UI на их интерфейсы. Сохранять bundle id local.cloudrelay.dashboard, macOS 13+, работающие сценарии и существующие установки rclone.

Не менять отдельные RcloneMac/, rclone-tui/ и .legacy/. Не менять .dep/.blueprint/ и извлечённый skill. Список исходных механизмов с кодовыми доказательствами — отмеченные пункты TODO.

## 2. Целевая карта SwiftPM

Предлагаемая реализационная раскладка по уже принятым границам Blueprint (наименования файлов могут меняться внутри модуля, контракты и ссылки сохранять):

    Package.swift
    Sources/
      Domain/
        Endpoint.swift
        Profile.swift
        Job.swift
        RoutePlan.swift
        Capability.swift
        FileEntry.swift
        DomainError.swift
        Contracts.swift
      Persistence/
        StateEnvelope.swift
        StateStore.swift
        StateMigration.swift
        BackupStore.swift
        SecretStore.swift
      Transport/
        LocalTransport.swift
        SSHTransport.swift
        ProcessEvents.swift
        ResourceLease.swift
      RcloneAdapter/
        RcloneRegistry.swift
        CapabilityProbe.swift
        ConfigManager.swift
        CommandCompiler.swift
        RCClient.swift
        EndpointAdapter.swift
      CoreEngine/
        JobScheduler.swift
        JobEngine.swift
        Recovery.swift
        RoutePlanner.swift
        Telemetry.swift
      ExplorerKit/
        PaneState.swift
        WorkspaceBrowser.swift
        FileIdentity.swift
        FileOperationPlanner.swift
        LinkResolver.swift
      MediaKit/
        ThumbnailService.swift
        PreviewService.swift
        MetadataService.swift
        CacheStore.swift
      RcloneMac/
        App.swift
        Dashboard.swift
        ExplorerViews/
        ProfileViews/
        RcloneManagerViews/
        TaskViews/
    Tests/
      DomainTests/
      PersistenceTests/
      TransportTests/
      RcloneAdapterTests/
      CoreEngineTests/
      ExplorerKitTests/
      MediaKitTests/
      IntegrationTests/
      Fixtures/

Существующий executable target RcloneMac можно сохранить как app target, чтобы не ломать запуск build.sh; логический слой CloudRelayApp соответствует ему. Это решение реализации, не новое требование. Package.swift объявляет внутр. targets с направлением зависимостей Domain ← Persistence/Transport/RcloneAdapter ← CoreEngine ← ExplorerKit/App. MediaKit использует Domain/интерфейсы чтения; AppKit/QuickLook на UI edge.

## 3. Переиспользование кода

| Текущий файл | Сохранить / извлечь | Целевые части | Заменить/довести |
|---|---|---|---|
| App.swift, Dashboard.swift | SwiftUI app, nav, transfer forms, telemetry cards/charts, queue/log/settings | RcloneMac | Один глобальный Model → view models и scoped services |
| Engine.swift | Process lifecycle, RC polling/limit, Stats, existing transfer options, queue UI contract, log tail | Domain, Transport, RcloneAdapter, CoreEngine | Durable job intent, independent executions, outcome certainty, capabilities |
| ArgumentEditor.swift | Basic parameters, literal flags/excludes, presets | RcloneAdapter CommandCompiler, profile/command UI | Dynamic flags/validation, revisioned profiles, consent preview |
| ExplorerIO.swift | childPath/validName, SSH argument quoting, Pipe drain, lsjson, stage download/size checks, rcat/moveto upload | Transport, EndpointAdapter | Qualified identity, bounded streaming, capability checks, no unsafe fallback |
| ExplorerState.swift | navigation, selection, clipboard, stale generation, cancel, operation feedback | ExplorerKit | Pane independence, operation planning to Core, persistent workspace |
| CloudBrowser.swift | list/grid, toolbar/context actions, search/sort, keyboard, Quick Look binding | RcloneMac/ExplorerViews | Tabs/two panes/views, richer search, links/duplicates, safe conflict dialog |
| ExplorerDrag.swift | AppKit DragView, NSFilePromiseProvider, upload URL | RcloneMac/ExplorerViews | Cross-endpoint intents and Core queue, safe default copy; no direct second job path |
| ExplorerMedia.swift | UTType, local/remote thumbnails, bounded actor, AVFoundation/ImageIO, optional ffmpeg, temporary preview | MediaKit | Disk TTL/LRU, quotas, metadata, consent, cleanup leases |
| build.sh, Assets | App packaging, icon, bundle id | release packaging | Single version source, build/test/release proof |

## 4. Порядок интеграции (синхронизирован с чекпоинтами)

- CP-01: baseline fixture tests → Domain/contracts + target skeleton, app still compiles.
- CP-02: durable state + profile manager + Keychain; legacy prefs read/migrate without hidden writes.
- CP-03: Local/SSH adapters and independent node context, current app switched gradually.
- CP-04: Rclone installation/config services; capability snapshot shared by compiler and explorer.
- CP-05: compile validated command, risk/preview/consent, forms.
- CP-06: job scheduler/persistence/recovery/telemetry; migrate existing direct engine to Core and keep transfer screen regression.
- CP-07: RoutePlanner and staged dependencies; prove partial failure semantics.
- CP-08: Explorer pane/identity/file actions; switch long mutations to same Core, preserve file promises and local browsing.
- CP-09: Media/cache services; performance measurement.
- CP-10: hardening, fixture/provider matrix, migration and local release packaging.

## 5. Ограничения реализации

- Не вводить SQLite/Rust/Go/server daemon в MVP. Самостоятельные future components не реализовывать преждевременно.
- Safe adapters first; no automatic config modification, real-cloud mutations, credential readout or cleanup outside owned stage.
- При реальном тестировании remotes/VPS использовать только disposable test path и разрешённые тестовые credentials. Если их нет — отметить integration blocked; unit/fake tests продолжаются.
- Нельзя считать checkbox базового кода runtime-проверкой. Существующий [x] сохраняется как историческая база, новую функциональную регрессию отмечать отдельным пунктом.
- При работе над одной задачей включить её dependencies, тест, evidence и status update; не перескакивать через открытый blocking gate.

Следующие документы: [TODO.md](TODO.md), [CHECKPOINTS.md](CHECKPOINTS.md), [ACCEPTANCE.md](ACCEPTANCE.md).
