# Структура и глубина выходных документов

Для нового комплекта используй встроенное дерево и шаблоны ниже. В существующем
комплекте сохрани принятые пути и ID. В режиме Promote сопоставь исходные
требования с продуктовыми контрактами и этапами. В Repository опирайся на
инвентаризацию интерфейсов, модулей и доказательств из исходников.

1. Создай карту разделов `docs/` по предметным областям и интерфейсам проекта.
2. Выдели страницу для каждой независимо реализуемой операции. Общие модели
   данных, ошибки и правила конфигурации вынеси в контракты, на которые ссылаются операции.
3. Построй `handbook/` из решений, этапов и контекста. Свяжи требования,
   контракты, критерии приёмки и задачи по [форматам roadmap](roadmap.md).
4. Свяжи корневые и секционные README с созданными страницами и проверь
   навигацию по [критериям качества](quality.md).

## Разделение ответственности

- Blueprint: исходное намерение, макет, протокол согласования, требования и архитектурные основания. Только read.
- docs/: нормативные продуктовые спецификации, разработческие контракты и документы использования. Факты о реализации отдельно.
- handbook/: процессы и постоянный контекст, ADR, планы, checkpoints, TODO, evidence и ограничения проверки.
- README.md проекта: короткая публичная/входная документация, если требуется; не заменять существующий README без запроса.
- Исходники/tests: доказательства фактического поведения; не source для отмены принятого поведения.

## Рекомендуемое дерево для нового комплекта

    docs/
      README.md
      _template.md
      00-project/
        README.md
        overview.md
        requirements.md
        main-rule.md
        glossary.md
      10-technology/
        README.md
        stack.md
        external-tools.md
      15-build-system/
        README.md
        build-and-release.md
      20-architecture/
        README.md
        overview.md
        modules.md
        project-structure.md
        principles/
        contracts/
          README.md
          <module>.md
        data-model/
          README.md
          <entity-or-aggregate>.md
        error-model.md
        limitations.md
        security.md
      20-features/
        README.md
        mvp-scope.md
        <subsystem>/
          README.md
          <operation>.md
        deferred/
          README.md
      35-configuration/
        README.md
        overview.md
        <profile-or-config>.md
        <valid-example>
      40-development/
        README.md
        coding-principles.md
        testing.md
        performance.md
      50-<actual-interface>/
        README.md
        <interface-or-user-scenario>.md
      reference/
        README.md
        <component>.md
    handbook/
      README.md
      adr/
        README.md
        template.md
        ADR-<existing-ID>-<topic>.md
      roadmap/
        README.md
        development-sequence.md
        stages/
          README.md
          <stage-ID>-<title>.md
        mvp-backlog.md
        todo-checklist.md
        task-template.md
        traceability.md
      context/
        README.md
        project.md
        implementation-baseline.md
        drift.md
        verification.md

Не копируй буквально: для CLI 50-cli, для GUI 50-ui, для библиотеки 50-api. Несколько surfaces — отдельные разделы. reference/ нужен для подробной AS-IS/reference документации при Repository/Reconcile; не дублируй там фактические сведения из feature docs, если они уже структурированы. Схемы/миграции выноси отдельно по необходимости. Если принятая структура уже иная, продолжи её. Каждый крупный раздел имеет содержательный индекс с реальными ссылками; не создавай пустых папок ради объёма.

## Метаданные

    ---
    title: "Название"
    status: review
    mvp: true
    source: ".dep/.blueprint/20-features/feature.md"
    ---

Относительные ссылки на точные файлы исходников/тестов; source_lines только после сверки. Для нескольких источников в тексте — ссылки, в source — основной путь или список. Статус draft/review/accepted/deferred — готовность документа, не состояние реализации. Accepted только по подтверждению владельца; существующий accepted раздел не downgrade/rewrite автоматически. mvp: false — вне текущего MVP, с будущим этапом. ADR дополнительно содержит id/date/status/replaces/replaced_by.

## Шаблоны рабочих контрактов

### Feature / Operation
Каждая независимо реализуемая операция — отдельная страница/контракт, сохраняй REQ/FEAT, source, приоритет/этап.
1. Цель: observable outcome, actor/caller.
2. Границы: included/excluded; capabilities/preconditions/access.
3. Вход: таблица field/тип/required/default/validation, enum/nullable, origin; пример запроса/argv/form/payload.
4. Выход: структурированные поля/тип/unknown/null и значение UI/API; пример success/partial/error.
5. Правила: алгоритм, ordering, state changes, conflicts, identity, concurrency, safety, limits.
6. Сценарии: normal, альтернативный, отказ/восстановление, mutation/side effects; requested ≠ acknowledged.
7. Ошибки: machine code/category, condition, retryable/unknown, side effects, next action.
8. Зависимости: module/data/config contracts, prerequisites и потребители.
9. Acceptance criteria: AC-… или дочерние IDs существующего AC, Given/When/Then или конкретный проверяемый результат. Ссылка на stage/tasks.

### Architecture module / API
Назначение, ответственность и запрещённая ответственность, public API signatures в проектном языке (или маркированный псевдокод), точные input/output/error schemas, versioning, concurrency/lifetime, dependencies/callers, guarantees и отказные примеры. Таблица модулей — карта, не замена самостоятельных контрактов. Не выдавай проектные signatures за существующие. Обнаруженный API — source path/symbol и предел проверки.

### Data/state model
Назначение, источник истины, scope/ownership, точные имена/type/required/null/default/enum/key/ref/index, constraints/relationships, lifecycle/retention/delete/security, сериализация/версия/migrations, пример payload. Для state machine — таблица from/event/precondition/to/side effects/error. AS-IS schema отдельно от целевой.

### Configuration / interface
Параметр/тип/range/default/source/priority/validation/invalid behavior, conflicts/override, secret refs, valid/invalid examples (синтетические). UI: action/enable condition/permission, loading/empty/partial/error, navigation/state, shortcuts если подтверждены; CLI: grammar/options/flags/defaults/exit/status/examples; API: methods, errors, response contract. Не выдумывай CLI для GUI-only проекта.

### Build and quality
Целевые версии/платформы из manifest и источника, локальные команды/test fixtures, artifact, release/migration/rollback, security constraints. Тестовый контракт связывает каждый AC с fixtures/observable outputs, performance metric/measurement method (target ≠ achieved).

Качественная спека позволяет отдельному разработчику реализовать и протестировать операцию без повторного чтения интервью. Общие нормы держи в каноническом контракте, не размножай по файлам.
