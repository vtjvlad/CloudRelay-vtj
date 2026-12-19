---
title: "Профили и разрешение настроек"
status: review
---

# Шесть независимых типов

Общие поля Profile определены в [модели](../30-architecture/data-model.md).

| Вид | Payload (проектный) | Правила |
|---|---|---|
| Connection | kind local/ssh, name, hostAlias?, hostname?, user?, port? 1..65535, identityPathRef?, secretRef?, sshAgent bool, knownHostsRef?, timeoutSec | local не содержит SSH options; host alias может наследовать ssh config; явное override отображается |
| Rclone | connectionID, binaryPathRef/installID, version/channel, configPathRef, configMode external/managed, lastCapabilityID? | Хост, версия, config path согласованы; remote names scoped to config |
| Transfer | transfers, checkers, bandwidth?, internalRetries, tpslimit?, chunkSize?, flagEntries[] | Положительные ints/размеры, валидировать capability и тип; не все flags применимы ко всем backend |
| Filter | orderedRules[{kind include/exclude/filter, pattern}], optional filterFileRef | Порядок значим; path ref на выбранном узле, не shell expansion |
| Task | operation, sourceEndpoints[], destinationEndpoints[], connectionID?, rcloneID?, transferID?, filterIDs[], overrides[], dryRun, priority, conflictPolicy, routePreference, dependencyTemplateRefs? | Validate operation arity/capabilities, dependencies remapped при запуске; multi-destination через route |
| Workspace | name, activeConnectionID?, activeRcloneID?, activeTransferID?, activeFilterIDs[], savedTabs, bookmarks[], paneLayout, viewMode, preferences | Defaults UI/нового draft; несколько независимых endpoint panes |

**Приоритет на этапе compilation:** app defaults → Workspace defaults → выбранные профильные значения → Task-specific overrides → явный one-run override. Managed safety/config/execution constraints не переопределяются ни на одном уровне. Если параметр другой команды/backend — ошибка с происхождением. Определять происхождение каждого effective value; scalar override заменяет, ordered filters compose in listed order (показывать итог, возможность replace на Task уровне); конфликт повторяемых flags согласно capability, неизвестное — явная validation issue. Secret refs разрешаются только runtime.

Выбранный executor должен соответствовать source/destination и Rclone profile, несовместимое сочетание — планировать маршрут или отказ, не угадывать. При submit зафиксировать IDs/revisions и значения, refs secrets остаются opaque; перед start verify current external dependencies. Import/export и delete см. [FEAT-004](../20-features/profiles.md).
