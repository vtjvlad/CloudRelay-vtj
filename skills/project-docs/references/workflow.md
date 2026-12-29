# Workflow: Promote / Reconcile

## Исходная точка

Найди root, AGENTS/instructions, Blueprint (.dep/.blueprint или .blueprint), existing docs/handbook и repo files, manifest, README, tests. При наличии example прочитай его root README, структуру, подробный feature, data/API contract, config, stage/ADR/TODO и context. Явно указанные ignored примеры читать по конкретному пути. Не менять example.

Запиши source commit/git status (или snapshot date) и digest Blueprint. Сохрани незакоммиченные правки. Найди ранее сформированные рабочие спецификации; не удаляй и не дублируй автоматически, назначь docs/handbook рабочими согласно запросу.

## Размещение процессных материалов

Секции Blueprint `60-documentation`, `70-adr`, `80-roadmap` и `90-context` задают правила и навигацию. Действующий журнал решений веди в `handbook/adr/`, план, TODO и трассировку — в `handbook/roadmap/`, текущий контекст, baseline, расхождения и проверки — в `handbook/context/`. Используй существующие документы и сохраняй их историю. Для статуса реализации опирайся на исходники и результаты проверок, а для целевых контрактов — на требования и согласованные решения.

## Source matrix + precedence

| Источник | Назначение |
|---|---|
| Явное решение владельца / accepted ADR и docs | нормативная договорённость; более позднее явное изменение supersedes |
| Blueprint + prompt/interview | исходные требования и rationale; draft/review не равно accepted |
| Текущие docs/handbook | рабочая спека и контекст; accepted behavior не переписывать по факту кода |
| Код/конфигурации/схемы/tests/build | доказательство AS-IS, проверить symbols/callers; не нормативная замена |
| Старые производные документы | материал для трассировки/evidence; статус перепроверяется |

Для каждого значимого требования/AC: исходное ID, source path/decision, expected behavior, AS-IS evidence/limit, planned change, work doc, stage/task. Не объявляй незафиксированную функцию подтверждённой. Конфликт accepted источников, меняющий поведение/права/данные/стоимость/совместимость — спросить при блокере либо отметить blocked; делегированные детали пометить proposal. Не ждать разрешения на запись, если явно заказана документация.

## Promote

1. Определи scope, taxonomy, сохранённые REQ/FEAT/ADR/T/AC IDs, deferred map. Дерево по предметам, не числу файлов примера.
2. Перенеси норму, не перескажи: выдели самостоятельные операции, общие нормы в architecture/data/config contracts. Заполни точные поля/типы/правила/примеры/ошибки/AC, различая факты и проектные решения. Сложная подсистема получает каталог и страницы операций, overview не замена.
3. В docs отдельно опиши current/target интерфейсы там, где различаются, с ссылкой на drift. Документ полезен после завершения задачи, не progress log.
4. В handbook вынеси ADR, отдельные stages/ (subphases, task IDs, dependsOn, exit criteria), TODO-checklist с [x] реализованных атомарных частей, context/evidence/verification. Не перенумеровывай IDs.
5. Root README обоих каталогов: карта, source policy, статус, активный этап. Не меняй Blueprint и не создавай монолитную .dep/.specification вместо docs/handbook.

## Reconcile

1. Changed scope по git diff/commits/paths; entrypoints, registration, callers, tests, schema/config. Сверь actual contract, не только diff.
2. Сопоставь изменения с feature/module docs, examples/defaults/errors/AC, ADR и stage tasks; проследи зависимые страницы.
3. Обнови AS-IS evidence. Если изменение согласовано — актуализируй target, сохрани IDs и историю; иначе drift/impact/next action, target не переписывать.
4. Синхронизируй canonical stage rows / TODO / context/traceability. Code-only не закрывает verified acceptance. Stage требует exit criteria и owner approval, когда принято в проекте.
5. Документируй фактические CLI/API/UI/flows в соответствующих docs/reference, labels current/planned. Не копируй второй roadmap в docs.
6. Проверь navigation, links, impacted tests, version contract, сохранение чужих правок. Не повышай release version без отдельной команды.
