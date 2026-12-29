---
title: Каталог требований Dependra
status: draft
mvp: false
source: .dep/.blueprint/README.md
---

# Каталог требований Dependra

ID присвоены существующим требованиям примера при оформлении трассировки. Охват соответствует этапам S01–S11.

| ID | Требование | Источник |
|---|---|---|
| REQ-001 | Ядро регистрирует инспекторы, а JS-парсер формирует SourceFile для их вызова. | [requirements](../30-architecture/requirements/module-contract.md) |
| REQ-002 | Команда базового анализа выдаёт сведения о переданном JS-файле. | [basic-file-information---B](../20-features/basic-file-information---B/README.md) |
| REQ-003 | Инспектор извлекает импорты и экспорты из поддерживаемых конструкций ESM и CJS. | [import-export-analysis---M](../20-features/import-export-analysis---M/README.md) |
| REQ-004 | Команда графа выводит зависимости анализируемого файла. | [dependency-analysis---M](../20-features/dependency-analysis---M/README.md) |
| REQ-005 | CLI MVP запускает нужные инспекторы, формирует text/JSON и возвращает предусмотренные коды выхода. | [50-user](../50-user/cli-flags.md) |
| REQ-006 | Флаги -a и -en выводят дополнительные поля файла и подробности экспортируемых сущностей. | [20-features](../20-features/README.md) |
| REQ-007 | Отчёт содержит диагностику циклов, неиспользуемых импортов и экспортов, а также неразрешимых путей. | [validation---D](../20-features/validation---D/README.md) |
| REQ-008 | Отдельные операции формируют секции окружения, команд, проверки окружения, зависимостей запуска и файлового I/O. | [20-features](../20-features/README.md) |
| REQ-009 | Доступны форматы Mermaid, Graphviz и JSON по контракту визуализации. | [visualization---E](../20-features/visualization---E/README.md) |
| REQ-010 | CLI применяет конфиги, профиль и явные флаги в заданном порядке приоритета. | [35-configurations](../35-configurations/README.md) |
| REQ-011 | Метаданные получаются через подключаемые провайдеры. | [metadata---U](../20-features/metadata---U/README.md) |
| REQ-012 | Тесты этапа покрывают визуализацию, профили, конфигурацию и метаданные. | [35-configurations](../35-configurations/README.md) |
| REQ-013 | Отчёт качества доступен при выключенном AI. При включении AI используется настроенный провайдер. | [code-quality-analysis---F](../20-features/code-quality-analysis---F/README.md) |
| REQ-014 | Операции проходят через правила preview, dry-run, backup и undo. Проверяется восстановление после сбоя. | [modifications](../20-features/modifications/README.md) |
| REQ-015 | TUI вызывает публичный API для анализа, операций, конфигурации и сохранения результатов. Будущие интерфейсы описаны контрактами. | [tui](../50-user/tui/README.md) |
| REQ-016 | Адаптер нового языка подключается без изменения публичного контракта core и регрессий JS. | [requirements](../30-architecture/requirements/module-contract.md) |
| REQ-017 | Layout документирует приложения и пакеты. Пакеты собираются, а переход к S11 требует одобрения. | [15-build-system](../15-build-system/monorepo-structure.md) |
| REQ-018 | После клонирования воспроизводится цепочка bootstrap, build, test и package. Порядок стадий и release policy задокументированы. | [15-build-system](../15-build-system/README.md) |
