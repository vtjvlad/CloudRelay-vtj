---
title: Трассировка требований Dependra
status: draft
mvp: false
source: .dep/.blueprint/00-project/requirements.md
---

# Трассировка требований Dependra

[Исходный каталог требований](../../.dep/.blueprint/00-project/requirements.md). В таблице объединены продуктовые критерии и задачи этапов, которые обеспечивают их выполнение.

| REQ | Контракт | AC | Задачи | Этап |
|---|---|---|---|---|
| REQ-001 | [inspector-contract](../../docs/20-architecture/inspector-contract.md) | Ядро регистрирует инспекторы, а JS-парсер формирует SourceFile для их вызова. | MVP-001, MVP-002, MVP-003, MVP-004 | [S01](stages/01-mvp-core.md#задачи) |
| REQ-002 | [basic-file-information](../../docs/20-features/analysis/basic-file-information.md) | Команда базового анализа выдаёт сведения о переданном JS-файле. | MVP-005 | [S01](stages/01-mvp-core.md#задачи) |
| REQ-003 | [import-export-analysis](../../docs/20-features/analysis/import-export-analysis.md) | Инспектор извлекает импорты и экспорты из поддерживаемых конструкций ESM и CJS. | MVP-006 | [S01](stages/01-mvp-core.md#задачи) |
| REQ-004 | [dependency-analysis](../../docs/20-features/analysis/dependency-analysis.md) | Команда графа выводит зависимости анализируемого файла. | MVP-007 | [S01](stages/01-mvp-core.md#задачи) |
| REQ-005 | [interface](../../docs/50-cli/interface.md) | CLI MVP запускает нужные инспекторы, формирует text/JSON и возвращает предусмотренные коды выхода. | MVP-008, MVP-009, MVP-010, MVP-011 | [S01](stages/01-mvp-core.md#задачи) |
| REQ-006 | [s02-flags](../../docs/50-cli/s02-flags.md) | Флаги -a и -en выводят дополнительные поля файла и подробности экспортируемых сущностей. | S02-001, S02-002, S02-003, S02-004, S02-005, S02-006, S02-007 | [S02](stages/02-deepen-analysis.md#задачи) |
| REQ-007 | [validation](../../docs/20-features/analysis/validation.md) | Отчёт содержит диагностику циклов, неиспользуемых импортов и экспортов, а также неразрешимых путей. | S03-001, S03-002, S03-003, S03-004, S03-005, S03-006, S03-007 | [S03](stages/03-validation.md#задачи) |
| REQ-008 | [s04-flags](../../docs/50-cli/s04-flags.md) | Отдельные операции формируют секции окружения, команд, проверки окружения, зависимостей запуска и файлового I/O. | S04-001, S04-002, S04-003, S04-004, S04-005, S04-006, S04-007, S04-008, S04-009, S04-010 | [S04](stages/04-environment-runtime.md#задачи) |
| REQ-009 | [visualization](../../docs/20-features/analysis/visualization.md) | Доступны форматы Mermaid, Graphviz и JSON по контракту визуализации. | S05-001, S05-004 | [S05](stages/05-visualization-config.md#задачи) |
| REQ-010 | [s05-config](../../docs/35-configuration/s05-config.md) | CLI применяет конфиги, профиль и явные флаги в заданном порядке приоритета. | S05-002, S05-005, S05-006 | [S05](stages/05-visualization-config.md#задачи) |
| REQ-011 | [metadata](../../docs/20-features/analysis/metadata.md) | Метаданные получаются через подключаемые провайдеры. | S05-003, S05-007 | [S05](stages/05-visualization-config.md#задачи) |
| REQ-012 | [s05-flags](../../docs/50-cli/s05-flags.md) | Тесты этапа покрывают визуализацию, профили, конфигурацию и метаданные. | S05-008 | [S05](stages/05-visualization-config.md#задачи) |
| REQ-013 | [s06-flags](../../docs/50-cli/s06-flags.md) | Отчёт качества доступен при выключенном AI. При включении AI используется настроенный провайдер. | S06-001, S06-002, S06-003, S06-004, S06-005, S06-006, S06-007 | [S06](stages/06-quality-ai.md#задачи) |
| REQ-014 | [README](../../docs/20-features/modifications/README.md) | Операции проходят через правила preview, dry-run, backup и undo. Проверяется восстановление после сбоя. | S07-001, S07-002, S07-003, S07-004, S07-005, S07-006, S07-007, S07-008, S07-009 | [S07](stages/07-modifications.md#задачи) |
| REQ-015 | [README](../../docs/20-features/deferred/README.md) | TUI вызывает публичный API для анализа, операций, конфигурации и сохранения результатов. Будущие интерфейсы описаны контрактами. | S08-001, S08-002, S08-003, S08-004, S08-005, S08-006, S08-007 | [S08](stages/08-tui-surfaces.md#задачи) |
| REQ-016 | [inspector-contract](../../docs/20-architecture/inspector-contract.md) | Адаптер нового языка подключается без изменения публичного контракта core и регрессий JS. | S09-001, S09-002, S09-003, S09-004, S09-005, S09-006, S09-007 | [S09](stages/09-multilang.md#задачи) |
| REQ-017 | [project-structure](../../docs/20-architecture/project-structure.md) | Layout документирует приложения и пакеты. Пакеты собираются, а переход к S11 требует одобрения. | S10-001, S10-002, S10-003, S10-004, S10-005 | [S10](stages/10-platform-monorepo.md#задачи) |
| REQ-018 | [README](../../docs/15-build-system/README.md) | После клонирования воспроизводится цепочка bootstrap, build, test и package. Порядок стадий и release policy задокументированы. | S11-001, S11-002, S11-003, S11-004, S11-005, S11-006, S11-007, S11-008 | [S11](stages/11-build-system.md#задачи) |

## Критерии приёмки

### REQ-001

Ядро регистрирует инспекторы, а JS-парсер формирует SourceFile для их вызова.

[inspector-contract](../../docs/20-architecture/inspector-contract.md) · [S01](stages/01-mvp-core.md#задачи)

### REQ-002

Команда базового анализа выдаёт сведения о переданном JS-файле.

[basic-file-information](../../docs/20-features/analysis/basic-file-information.md) · [S01](stages/01-mvp-core.md#задачи)

### REQ-003

Инспектор извлекает импорты и экспорты из поддерживаемых конструкций ESM и CJS.

[import-export-analysis](../../docs/20-features/analysis/import-export-analysis.md) · [S01](stages/01-mvp-core.md#задачи)

### REQ-004

Команда графа выводит зависимости анализируемого файла.

[dependency-analysis](../../docs/20-features/analysis/dependency-analysis.md) · [S01](stages/01-mvp-core.md#задачи)

### REQ-005

CLI MVP запускает нужные инспекторы, формирует text/JSON и возвращает предусмотренные коды выхода.

[interface](../../docs/50-cli/interface.md) · [S01](stages/01-mvp-core.md#задачи)

### REQ-006

Флаги -a и -en выводят дополнительные поля файла и подробности экспортируемых сущностей.

[s02-flags](../../docs/50-cli/s02-flags.md) · [S02](stages/02-deepen-analysis.md#задачи)

### REQ-007

Отчёт содержит диагностику циклов, неиспользуемых импортов и экспортов, а также неразрешимых путей.

[validation](../../docs/20-features/analysis/validation.md) · [S03](stages/03-validation.md#задачи)

### REQ-008

Отдельные операции формируют секции окружения, команд, проверки окружения, зависимостей запуска и файлового I/O.

[s04-flags](../../docs/50-cli/s04-flags.md) · [S04](stages/04-environment-runtime.md#задачи)

### REQ-009

Доступны форматы Mermaid, Graphviz и JSON по контракту визуализации.

[visualization](../../docs/20-features/analysis/visualization.md) · [S05](stages/05-visualization-config.md#задачи)

### REQ-010

CLI применяет конфиги, профиль и явные флаги в заданном порядке приоритета.

[s05-config](../../docs/35-configuration/s05-config.md) · [S05](stages/05-visualization-config.md#задачи)

### REQ-011

Метаданные получаются через подключаемые провайдеры.

[metadata](../../docs/20-features/analysis/metadata.md) · [S05](stages/05-visualization-config.md#задачи)

### REQ-012

Тесты этапа покрывают визуализацию, профили, конфигурацию и метаданные.

[s05-flags](../../docs/50-cli/s05-flags.md) · [S05](stages/05-visualization-config.md#задачи)

### REQ-013

Отчёт качества доступен при выключенном AI. При включении AI используется настроенный провайдер.

[s06-flags](../../docs/50-cli/s06-flags.md) · [S06](stages/06-quality-ai.md#задачи)

### REQ-014

Операции проходят через правила preview, dry-run, backup и undo. Проверяется восстановление после сбоя.

[README](../../docs/20-features/modifications/README.md) · [S07](stages/07-modifications.md#задачи)

### REQ-015

TUI вызывает публичный API для анализа, операций, конфигурации и сохранения результатов. Будущие интерфейсы описаны контрактами.

[README](../../docs/20-features/deferred/README.md) · [S08](stages/08-tui-surfaces.md#задачи)

### REQ-016

Адаптер нового языка подключается без изменения публичного контракта core и регрессий JS.

[inspector-contract](../../docs/20-architecture/inspector-contract.md) · [S09](stages/09-multilang.md#задачи)

### REQ-017

Layout документирует приложения и пакеты. Пакеты собираются, а переход к S11 требует одобрения.

[project-structure](../../docs/20-architecture/project-structure.md) · [S10](stages/10-platform-monorepo.md#задачи)

### REQ-018

После клонирования воспроизводится цепочка bootstrap, build, test и package. Порядок стадий и release policy задокументированы.

[README](../../docs/15-build-system/README.md) · [S11](stages/11-build-system.md#задачи)
