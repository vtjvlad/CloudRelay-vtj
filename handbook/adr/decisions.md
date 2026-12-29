---
title: "Реестр решений"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/decisions.md"
---

# Реестр решений

| ID | Решение | Статус | Связанный документ |
|---|---|---|---|
| [ADR-001](ADR-001-baseline-and-target.md) | AS-IS + TO-BE | принято владельцем | [Документ](../context/implementation-baseline.md) |
| [ADR-002](ADR-002-product-scope.md) | CloudRelay = Rclone GUI + Cloud Manager + Cloud Orchestrator | принято владельцем | [Документ](../../docs/00-project/README.md) |
| [ADR-003](ADR-003-hybrid-topology.md) | Гибридная архитектура с автономным Mac, независимыми VPS и необязательным центральным сервером | принято владельцем | [Документ](../../docs/20-architecture/README.md) |
| [ADR-004](ADR-004-mvp.md) | MVP = Core + Explorer; Worker, Orchestrator и Server позже | принято владельцем | [Документ](../../docs/00-project/scope.md) |
| [ADR-005](ADR-005-local-rclone-and-ssh.md) | Локальный rclone + улучшенный SSH в MVP | принято владельцем | [Документ](../../docs/20-features/execution/README.md) |
| [ADR-006](ADR-006-single-user.md) | Один пользователь с различными настраиваемыми профилями | принято владельцем | [Документ](../../docs/00-project/scope.md) |
| [ADR-007](ADR-007-profile-types.md) | Шесть независимых типов профилей: Connection, Rclone, Transfer, Filter, Task, Workspace | принято владельцем | [Документ](../../docs/35-configuration/profiles.md) |
| [ADR-008](ADR-008-rclone-management.md) | Полное управление rclone: выбор, несколько версий, конфигурации/remotes, авторизация, установка, обновление, stable/beta, откат, Mac/VPS | принято владельцем | [Документ](../../docs/20-features/rclone-manager/README.md) |
| [ADR-009](ADR-009-command-levels.md) | Basic + Advanced + Expert; параметры зависят от выбранной версии rclone | принято владельцем | [Документ](../../docs/20-features/commands/README.md) |
| [ADR-010](ADR-010-explorer.md) | Полнофункциональный Explorer: вкладки, две панели, представления, операции, drag-and-drop, медиа, ссылки, поиск, batch, конфликты, кэш и очередь Core | принято владельцем | [Документ](../../docs/20-features/explorer/README.md) |
| [ADR-011](ADR-011-swift.md) | Swift: UI SwiftUI/AppKit, Core и Explorer на Swift, внешний rclone CLI/RC | принято владельцем | [Документ](../../docs/10-technology/README.md) |
| [ADR-012](ADR-012-local-storage.md) | JSON/plist для локального состояния | принято владельцем | [Документ](../../docs/20-architecture/data-model.md) |
| [ADR-013](ADR-013-secrets.md) | Keychain для секретов CloudRelay; ссылки на внешние SSH/rclone-конфиги; импорт/экспорт без секретов по умолчанию; резервное копирование перед изменением | принято владельцем | [Документ](../../docs/20-architecture/security.md) |
| [ADR-014](ADR-014-durable-queue.md) | Постоянная очередь Core, параллелизм, приоритеты, управление состояниями, retries, восстановление, история, мониторинг, зависимости | принято владельцем | [Документ](../../docs/20-features/tasks/README.md) |
| [ADR-015](ADR-015-routing.md) | Ручная и автоматическая маршрутизация + промежуточные хранилища и multi-destination | принято владельцем | [Документ](../../docs/20-features/routing/README.md) |
| [ADR-016](ADR-016-delegated-design.md) | Делегировать оставшееся техническое проектирование | принято владельцем | [Документ](../../.dep/.blueprint/README.md) |
| [ADR-017](ADR-017-module-boundaries.md) | Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM | делегировано | [Документ](../../docs/20-architecture/README.md) |
| [ADR-018](ADR-018-versioned-storage.md) | Versioned JSON envelope, atomic replace, backups и opaque refs | делегировано | [Документ](../../docs/20-architecture/data-model.md) |
| [ADR-019](ADR-019-job-state.md) | Durable job state machine; unknownOutcome/locks/consent digest, safe retries | делегировано | [Документ](../../docs/20-features/tasks/README.md) |
| [ADR-020](ADR-020-backend-capabilities.md) | Backend capability gating, typed endpoints и безопасная link/conflict identity | делегировано | [Документ](../../docs/20-features/explorer/README.md) |
| [ADR-021](ADR-021-staging.md) | Явный staging DAG, verified results и cleanup lease | делегировано | [Документ](../../docs/20-features/routing/README.md) |
| [ADR-022](ADR-022-managed-versions.md) | Managed versions side-by-side, update/rollback и secure config backup | делегировано | [Документ](../../docs/20-features/rclone-manager/README.md) |
| [ADR-023](ADR-023-defaults-and-quality.md) | Начальные limits/retention/test gates | делегировано | [Документ](../../docs/35-configuration/defaults.md) |
| [ADR-024](ADR-024-interface-parity.md) | GUI, CLI и TUI развиваются параллельно с полным функциональным паритетом | принято владельцем | [Документ](../../docs/50-terminal/shared-contract.md) |
| [ADR-025](ADR-025-shared-profiles.md) | Общие профили для GUI, CLI и TUI с настройками оформления внутри профиля | принято владельцем | [Документ](../../docs/35-configuration/profiles.md) |
