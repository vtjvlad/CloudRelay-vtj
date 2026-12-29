---
title: "Публичная и проектная документация"
status: review
---

# Публичная и проектная документация

## Аудитории и источники

| Документ | Аудитория / источник истины |
|---|---|
| Root README | User/developer: measured features, minimum OS, build and launch; sync actual release/version |
| User Guide | GUI, CLI и TUI: профили, SSH, версии, маршруты, Explorer, согласие, неопределённый исход. Для CLI — команды и коды выхода, для TUI — клавиши и экраны |
| Developer guide | module contracts, build/test commands, migration and logging |
| Changelog | Release deltas and supported matrices, known limitations with evidence |
| Blueprint | Project requirements and decisions; distinguish AS-IS and TO-BE |

## Размещение

Корневой [README](../../../README.md) служит точкой входа в репозиторий. Руководства, примеры, параметры CLI и инструкции по установке публикуются для конкретной версии после проверки задействованных функций. Changelog сопровождает релиз. Текущие справки находятся в [docs/reference](../../../docs/reference/README.md). Целевые контракты остаются в проектной спецификации, причины принятых решений — в [журнале ADR](../../../handbook/adr/README.md). См. [порядок обновления](maintenance.md).
