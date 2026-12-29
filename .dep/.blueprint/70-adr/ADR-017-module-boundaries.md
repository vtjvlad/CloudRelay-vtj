---
title: "ADR-017 · Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM"
status: review
---

# ADR-017 · Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../30-architecture/README.md).

## Решение

Typed Domain/Transport/RcloneAdapter/Core/Explorer/Media/Persistence boundaries, macOS 13+ и SwiftPM.

## Последствия

UI не владеет processes, interfaces допускают future Worker; platform baseline сохраняется.
