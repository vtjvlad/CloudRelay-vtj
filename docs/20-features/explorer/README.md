---
title: "FEAT-007 — Explorer"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/explorer.md"
---

# FEAT-007 — Explorer

REQ-008,REQ-009. Владелец выбирает независимые locations (Mac, VPS, remotes), открывает несколько вкладок, две панели, навигацию breadcrumbs/back/forward/up, bookmarks/history, list/table/grid/gallery. Search текущей папки или явно recursive, по имени/extension/size/date/type; сортировка, multi-select. Каждая панель имеет свой Endpoint, query, sort, history, selection и generation ID; переключение не меняет connection активной задачи.

## Операции
| Действие | Правило и критерий |
|---|---|
| Open folder/file | Навигация или preview; ошибки auth/permission/offline с retry |
| Copy/cut/paste, DnD | Внутри Explorer или Mac Finder файловые обещания/URL; по умолчанию copy, move явно выбран; submit Core route для долгих операций |
| Upload/download | Mac/VPS/cloud в выбранной папке; progress, cancellation, staging/atomic commit там, где подтверждено |
| Rename/create folder | Проверка имени, source identity, conflicts; не перезаписывать молча |
| Batch rename | Preview old→new, выявить duplicates/cycles; для циклов поддерживаемый staged plan либо block; отчёт по элементу |
| Delete | Удаление выбранных файлов/папок с явной recursive scope; trash при подтверждённой поддержке, иначе необратимость и confirmation |
| Send to Core | Выбранные qualified endpoints становятся draft; plan preview и consent сохраняются |
| Link / alias / shortcut | Показывать тип/значок, доступную цель и broken/unresolved state; открыть цель после проверки access, не выполнять произвольный код |

Конфликты: Skip default, Keep both с проверяемым уникальным именем, Replace только явный выбор (для folder merge отдельный preview; без неявного recursive delete). Перепроверить identity/mtime/version и существование target непосредственно перед мутацией. Если безопасная целевая идентификация невозможна — read-only/blocked, но запись остаётся видимой. Provider duplicate names показываются отдельно с provider ID при доступности; путь не используется как единственный ID, операции по ID только при подтверждённой поддержке. Link resolution bounded depth 16, cycle detection; symlink/alias не разыменовывать при copy/delete по умолчанию. Copy link как link если backend умеет; иначе предложить явное follow или skip. Broken link не скрывать. Local macOS alias и symlink различны, cloud shortcuts обрабатывает provider adapter. Не обещать сохранение link semantics между несовместимыми backend. При разрешении ссылки вне текущего корня показать target, потребовать разрешение на выход при мутации.

## Отказные сценарии
Folder generation исключает старый результат после навигации; loading/empty/offline/error различаются. Cached listing помечается stale, mutation требует fresh check. Batch допускает partial result, не объявлять весь результат success; отмена останавливает новые элементы, текущий требует outcome. Не разрешать move папки в собственное поддерево даже через известный alias. Permission/capability errors показывают доступные действия. Во время фоновой задачи unrelated panes доступны, mutating конфликтующие endpoints locked.

**Приёмка:** две панели Mac/VPS, вкладки Drive, четыре представления, поиск по всем полям; DnD за пределы приложения/между панелями; batch rename, конфликт Skip/Replace/Keep both; видны local alias/symlink/broken и cloud shortcut/duplicate (fixture + supported remote), работа открытия, не deleting target link. [Медиа](../media/README.md), [контракты](../../20-architecture/contracts.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-012,T-013,T-014,T-017.

- [Навигация по расположениям](navigate.md)

- [Копирование и перенос файлов](transfer.md)

- [Переименование файлов](rename.md)

- [Удаление файлов и папок](delete.md)

- [Открытие ссылки](resolve-link.md)

- [Создание папки](create-folder.md)
