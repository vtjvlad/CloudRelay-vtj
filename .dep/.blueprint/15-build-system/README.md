---
title: "Сборка и выпуск"
status: review
---

# Сборка и выпуск


**Целевые артефакты:** CloudRelay.app, прежний bundle ID local.cloudrelay.dashboard; SwiftPM targets Domain, Persistence, Transport, RcloneAdapter, CoreEngine, ExplorerKit, MediaKit, CloudRelayApp и соответствующие tests. Managed rclone хранится отдельно от app bundle.

1. Validate manifest, resolve зафиксированные зависимости.
2. swift test — unit и fake adapters, затем swift build -c release на macOS.
3. build.sh — формирование dist/CloudRelay.app, Info.plist, иконки, подписи.
4. Проверить подпись, версию, открытие и migration на копии пользовательских данных; local-only, disposable SSH и remote smoke tests.
5. Обновить changelog и docs, сохранить предыдущий артефакт для rollback.

Текущий script объявляет 0.4.0 и ad hoc codesign; README описывает 0.3. Делегировано: единый источник версии и проверка согласованности; не устанавливать в /Applications автоматически, не изменять Homebrew/system rclone. Публичное нотариальное удостоверение/автопубликация отложены. Персональный build может использовать ad hoc; существование signing identity не предполагается. Secrets не попадают в артефакты/fixtures.

[Контракты](../30-architecture/contracts.md), [тесты](../40-development-guidelines/testing.md), [AS-IS](../80-roadmap/baseline.md).
