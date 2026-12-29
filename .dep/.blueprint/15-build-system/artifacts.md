---
title: "Артефакты сборки"
status: review
source: "../../../build.sh"
---

# Артефакты сборки

- Текущий скрипт формирует `dist/CloudRelay.app` с исполняемым файлом `Contents/MacOS/RcloneMac` и bundle ID `local.cloudrelay.dashboard`. В Info.plist скрипт записывает версию 0.4.0.
- Целевой выпуск включает `CloudRelay.app` и терминальный артефакт с CLI и интерактивным TUI. Вариант поставки терминальных точек входа уточняется в T-021.
- Управляемые версии rclone хранятся отдельно от .app. Поведение при смене версии и откате описывает [Rclone Manager](../20-features/rclone-manager.md).

Источники наблюдений и различие версий скрипта и README зафиксированы в [baseline](../80-roadmap/baseline.md).
