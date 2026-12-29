---
title: "ADR-022 · Managed versions side-by-side, update/rollback и secure config backup"
status: review
mvp: true
source: "../../.dep/.blueprint/70-adr/ADR-022-managed-versions.md"
id: "ADR-022"
---

# ADR-022 · Managed versions side-by-side, update/rollback и secure config backup

**Статус решения:** делегировано.

## Контекст и основание

[Архив проектных решений](../../.dep/.blueprint/prompt.md), Q-015, делегирование технического проектирования. [Связанный документ](../../docs/20-features/rclone-manager/README.md).

## Решение

Managed versions side-by-side, update/rollback и secure config backup.

## Последствия

Не перезаписывать чужие установки, проверять release source и версию.
