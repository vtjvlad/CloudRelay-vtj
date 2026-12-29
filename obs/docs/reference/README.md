---
title: "Текущая реализация CloudRelay"
status: review
mvp: true
source: "../../handbook/context/implementation-baseline.md"
---

# Текущая реализация CloudRelay

Снимок ветки `skls` на `c354b97`. Справка основана на проверке исходников. Сборка SwiftPM прошла на macOS.

| Вход | Наблюдаемое поведение |
|---|---|
| [CloudRelay.app](../../../Sources/RcloneMac/App.swift) | SwiftPM объявляет один executable target для macOS 13+. Окно создаёт Dashboard. |
| [Transfer / Queue](../../../Sources/RcloneMac/Dashboard.swift) | Интерфейс вызывает Model для локального или SSH-исполнения. Параметры задания сохраняются в очереди процесса. [Флаги, ручной ввод и выбор исключений](transfer-options.md). |
| [Explorer](../../../Sources/RcloneMac/CloudBrowser.swift) | Одно рабочее подключение, навигация, контекстные действия и «Download to Mac…» с системным выбором папки. В Transfer для назначения доступна кнопка «Mac folder». [Сценарий выбора папки](mac-folder-download.md) описывает поведение и условия для локального исполнения. |
| [Панель инструментов и Settings](../../../Sources/RcloneMac/Dashboard.swift) | Панель инструментов и Touch Bar используют общие действия навигации, обновления подключений и управления передачей. В Settings доступны пресет, тема, акцент и параметры прозрачности. Настройки оформления сохраняются локально. |
| [rclone-tui 0.1](../../../rclone-tui/README.md) | Отдельная историческая Python-утилита со своими командами и каталогом логов. Корневой manifest объявляет только macOS GUI. Общий CLI и TUI CloudRelay запланированы. |

[Источники и границы проверки](../../handbook/context/implementation-baseline.md) · [Расхождения с целевыми контрактами](../../handbook/context/drift.md)
