---
title: "Этапы сборки"
status: review
mvp: true
source: "../../.dep/.blueprint/15-build-system/build-stages.md"
---

# Этапы сборки

| Этап | Текущая ветка | Целевой выпуск |
|---|---|---|
| Сборка | SwiftPM собирает executable RcloneMac на macOS | Общие модули и точки входа GUI, CLI и TUI собираются из одной ревизии |
| Проверки | В корневом SwiftPM manifest объявлен один executable target | Unit-тесты и тесты с подставными адаптерами проходят перед упаковкой |
| Упаковка | `bash build.sh` формирует .app в `dist/`, создаёт Info.plist и иконку, применяет ad hoc подпись | GUI и терминальный артефакт получают одну версию, проходят дымовые проверки |

Точка входа текущей сборки — [build.sh](../../build.sh). Объём целевых работ определён задачами T-001, T-021 и T-020 в [TODO](../../handbook/roadmap/mvp-backlog.md).
