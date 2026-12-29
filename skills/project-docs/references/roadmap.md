# Handbook: ADR, roadmap, checkpoints и evidence

## ADR

Рабочие записи, реестр и связанные открытые вопросы находятся в `handbook/adr/`. В `.dep/.blueprint/70-adr/` хранятся правила ведения журнала. При актуализации обновляй существующий журнал и сохраняй его ID. Перед подготовкой новой записи получи подтверждение владельца, затем подготовь черновик. Финальная запись оформляется после согласования.

Отдельная запись для существенного решения, не для каждой правки: ID, date, status, context/problem, alternatives + criteria, solution/rationale, consequences/risks, affected docs/tasks и source consent. При переносе не придумывай отсутствующие альтернативы/дату. Owner decisions сохраняют accepted; делегированная детализация review/proposed, не явное одобрение итогового документа. ADR index с реальными ссылками.

## Roadmap
Большие stages/checkpoints (сохранить E/S/CP/прочие project IDs), subphases, tasks. У каждого stage отдельный файл в handbook/roadmap/stages/:
- stage ID/name/scope/status/dependsOn, MVP/deferred/non-goals, affected docs/REQ.
- подэтапы и atomic tasks: stable ID, description, priority, dependencies, status, spec/REQ, AC, expected result, evidence.
- checklist, exit criteria (объективные outputs/test/evidence), blockers, owner approval where required.
- deferred → future stage; не включать их в MVP gates.

Stages могут идти параллельно по зависимостям, не навязывай линейность без причины. Не менять существующие IDs. development-sequence.md описывает граф и gates; mvp-backlog.md — активный backlog; task-template.md — шаблон.

## Каноническая таблица и TODO (новый комплект)

В stage используй таблицу с заголовками, которые может проверить валидатор:

    | ID | Задача | priority | status | dependsOn | spec | AC | evidence |
    |---|---|---|---|---|---|---|---|
    | T-001.01 | Local argv adapter | P0 | implemented-static | — | [REQ-001…](../../../docs/20-features/...) | AC-001 | [path/symbol](../../../Sources/...) |
    | T-001.02 | Recovery test | P0 | planned | T-001.01 | [REQ-001…](...) | AC-001 | — |

Stage rows — канон task states. todo-checklist.md — синхронизируемый summary:

    ## <stage> — <name>
    - [x] T-001.01: Local argv adapter — implemented-static, code evidence; acceptance не проверена
    - [ ] T-001.02: recovery test
    - [ ] Exit criteria <stage>: <concrete conditions>

Existing projects: preserve format, synchronize stage/backlog and checklist. Не переименовывай old IDs; при split сохраняй parent ID и дочерние ID (mapping). traceability table REQ | docs/contract | AC | task(s) | stage/checkpoint; acceptance IDs могут быть детальнее исходных, сохраняй ancestry.

## Статусы реализации

| status | Чекбокс | Смысл |
|---|---|---|
| planned / pending / blocked / in-progress | [ ] | открытая работа |
| implemented-static | [x] | атомарный механизм кодом, source и scope рядом |
| verified | [x] | фактический тест конкретного сценария с evidence |
| partial | [ ] | разделить на [x] и [ ] части |
| deferred/cancelled | [ ] или отдельный явно помеченный раздел | не входит в текущий scope |

Existing статусы языка проекта сопоставить явно. Не закрывай target feature по одной базовой части, stage с незакрытым AC. Включай существующий функционал в stages/TODO, не исключай; code-evidence [x] отдельно от [ ] verification. Не присваивай accepted документу по коду.

## Context
Project context — карта актуальных решений/версий/entrypoints, scope, conventions, known gaps, active checkpoint and next task. Не копия prompt/лога переписки. Baseline ledger evidence + limit; drift expected/observed/impact/next task; verification date/commit/scope, actual commands/results or missing runtime. Сохранять историю и обновлять только затронутое.
