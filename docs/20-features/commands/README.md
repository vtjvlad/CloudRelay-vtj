---
title: "FEAT-003 — конструктор команд"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/commands.md"
---

# FEAT-003 — конструктор команд

REQ-003. Вход: draft, operation, capability snapshot, параметры; выход: CommandSpec, redacted CLI preview, risk assessment или validation error.

| Уровень | Контракт MVP |
|---|---|
| Basic | Формы copy/sync/move/bisync/check, mkdir/delete/deletefile, copyto/moveto; info/list/size при поддержке. Проверяем endpoints и эффект каждой формы. |
| Advanced | Динамический каталог command/global/backend flags из возможностей выбранной версии; типизированные inputs где возможно; include/exclude/filter с порядком. |
| Expert | Произвольная команда rclone через редактор argv, preview, stdout/stderr console; не shell и не произвольный executable. |

Планирование: resolve профиль → validate command/arity/path/flags → risk → preview executor/config → confirm plan → submit snapshot. Неизвестная способность = объяснимый отказ; управляемые RC/auth/log/config flags не переопределяются произвольно. Команды с interactive/TTY/mount или несовместимым RC требуют отдельного поддерживаемого режима, иначе явно unavailable для текущего исполнения. Не обещать universal RC stats. Аргументы literal без shell expansion; delimiter только согласно синтаксису выбранной команды. Preview с маскировкой sensitive values.

Risk: read-only, write/copy, destructive/unknown. Скопировать — conflict policy, sync/move/bisync/delete/purge/dedupe/unknown effect — указать источник/назначение, предупреждение, dry-run при поддержке, confirmation по digest плана; root purge требует отдельного текстового подтверждения пути. Dry-run не равен завершению реальной операции. Смена версии или effective snapshot аннулирует старое согласие, revalidate.

**Приёмка:** Unicode/пробелы/кавычки передаются буквально; exclude сохранён; reserved flag даёт причину; dry-run не изменяет данные; destructive queue подтверждён; неизвестный результат без autoretry. [Профили](../../35-configuration/profiles.md), [контракты](../../20-architecture/contracts.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-007, T-017.
