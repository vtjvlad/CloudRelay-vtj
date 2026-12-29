---
title: "Transfer — выбор папки назначения на Mac"
status: review
mvp: true
source: "../../../Sources/RcloneMac/Dashboard.swift"
---

# Transfer — выбор папки назначения на Mac

Текущее поведение ветки skls. Сценарий относится к локальному исполнителю. В поле **SSH host** оставьте пустое значение, чтобы установленный на Mac rclone мог обратиться к локальной папке.

1. В **From** укажите источник, доступный локальному rclone, например путь в настроенном облачном remote.
2. В поле **To** нажмите **Mac folder**, выберите одну папку и подтвердите **Download here**. В поле назначения появится её абсолютный путь, а режим переключится на **Copy**.
3. Проверьте маршрут и запустите передачу обычным действием **Start**. При необходимости используйте **Dry run**.

Отмена диалога сохраняет прежний путь и режим. Во время активного переноса редактор маршрута недоступен. При заполненном SSH host кнопка остаётся доступной вне активного задания, но выбранный путь будет передан rclone на VPS. Это ограничение описано в [журнале расхождений](../../handbook/context/drift.md).

Источники статической проверки — [Dashboard.transferView](../../../Sources/RcloneMac/Dashboard.swift), [Model.start](../../../Sources/RcloneMac/Engine.swift) и [ExplorerIO.configure](../../../Sources/RcloneMac/ExplorerIO.swift). Проверка локального сценария и отмены диалога относится к [T-001](../../handbook/roadmap/stages/E0-baseline.md). Загрузка из контекстного меню Explorer имеет собственный обработчик в [CloudBrowser](../../../Sources/RcloneMac/CloudBrowser.swift).
