---
title: "ADR-017 · Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-017-module-boundaries.md"
id: "ADR-017"
---

# ADR-017 · Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-architecture/README.md).

## Решение

Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM.

## Последствия

UI не владеет processes, interfaces допускают future Worker; platform baseline сохраняется.
