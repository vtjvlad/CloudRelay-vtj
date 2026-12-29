---
title: "FEAT-002 — Rclone Manager"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/rclone-manager.md"
---

# FEAT-002 — Rclone Manager

REQ-002. Input: узел, version/config reference. Result: выбранный бинарник, capability snapshot, remote state. Мутации по явному действию владельца.

**Версии:** обнаруживать существующие executables и ручной путь на Mac/VPS; probe version и help, не менять PATH. Managed install stable/beta — отдельный пользовательский каталог на конкретном узле, проверить platform, источник и доступные подтверждённые checksum/подпись, затем version/capability. Если невозможно подтвердить происхождение — отказ managed install; ручной выбор внешнего бинарника остаётся. Не sudo и не запускать неизвестный install script. Update = install beside → probe → switch выбранного профиля; failed update сохраняет старый. Rollback — выбор прошлой проверенной версии, deletion блокируется при active references. Beta помечается отдельно. На VPS те же правила и preflight права/место/SSH.

**Конфиги:** существующий путь read/use без перезаписи; новый managed config можно создать отдельно. Выбор binary/config/узла явный. Create/edit/delete remote и reconnect через поддерживаемый интерфейс выбранной версии; перед изменением backup и блокировка конкурирующих мутаций по config. Обнаружить external drift, не перезаписать незаметно. OAuth/2FA/interactive авторизация в поддерживаемом режиме, ручной шаг/отмена при необходимости; не обходить ограничения провайдера. Failed auth = authRequired, не ready. Не копировать config между узлами по умолчанию; credentials в rclone остаются в его конфиге. Restore backup — явное действие после preview.

**Приёмка:** две версии и два config-профиля; неудачное обновление сохраняет рабочий; откат; backup до edit; reconnect без утечки tokens; smoke Mac и VPS. [Безопасность](../../20-architecture/security.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-005, T-006, T-018.

- [Выбор версии rclone](select-version.md)

- [Изменение remote](edit-remote.md)
