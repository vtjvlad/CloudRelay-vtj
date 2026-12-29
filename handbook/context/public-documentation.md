---
title: "Публичная и проектная документация"
status: review
mvp: true
source: "../../.dep/.blueprint/60-documentation/public-documentation.md"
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

Корневой [README](../../README.md) служит точкой входа в репозиторий. Руководства пользователя и разработчика планируются на этапе Promote + Repository. Changelog сопровождает релиз. Blueprint хранит проектные решения и критерии приёмки. См. [порядок обновления](documentation-maintenance.md).
