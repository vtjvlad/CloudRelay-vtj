---
title: "Сборка и выпуск"
status: review
mvp: true
source: "../../.dep/.blueprint/15-build-system/README.md"
---

# Сборка и выпуск

**Целевые артефакты:** CloudRelay.app с bundle ID local.cloudrelay.dashboard и терминальный артефакт с CLI и интерактивным TUI. Оба собираются из одной ревизии и используют общий источник версии релиза. SwiftPM включает общие модули Domain, Persistence, Transport, RcloneAdapter, CoreEngine, ExplorerKit, MediaKit, слой прикладных операций и точки входа GUI/CLI/TUI. Managed rclone хранится отдельно от app bundle.

1. Validate manifest, resolve зафиксированные зависимости.
2. swift test — unit и fake adapters, затем swift build -c release на macOS.
3. Упаковать dist/CloudRelay.app с Info.plist, иконками и подписью, а также терминальный артефакт с документированным способом запуска.
4. Проверить подпись, согласованность версий, открытие .app, CLI без открытого GUI и TUI в терминале. Проверить миграцию на копии пользовательских данных и выполнить local-only, disposable SSH и remote smoke tests.
5. Обновить changelog и docs, сохранить предыдущий артефакт для rollback.

Текущий script объявляет 0.4.0 и ad hoc codesign; README описывает 0.3. Делегировано: единый источник версии и проверка согласованности; не устанавливать в /Applications автоматически, не изменять Homebrew/system rclone. Публичное нотариальное удостоверение/автопубликация отложены. Персональный build может использовать ad hoc; существование signing identity не предполагается. Secrets не попадают в артефакты/fixtures.

[Контракты](../20-architecture/contracts.md), [тесты](../40-development/testing.md), [AS-IS](../../handbook/context/implementation-baseline.md).

## Документы раздела

- [Этапы сборки](build-stages.md)
- [Артефакты сборки](artifacts.md)
- [Проверка изменений при разработке](development-workflow.md)
- [Порядок выпуска](release-system.md)
