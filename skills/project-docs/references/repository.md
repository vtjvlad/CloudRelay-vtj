# Документация из файлов проекта: AS-IS

Режим Repository / часть Reconcile. Источники: исходники, existing docs/handbook, manifest, schema/migration/test/fixture, scripts. Определи scope по entrypoint/build manifest; отдели legacy, examples, generated, vendored, unused definitions. Не читать private configs, secrets, production DB contents или env values. Не запускать импорт модуля ради анализа; test/build/runtime только в разрешённом изолированном scope без внешних мутаций. Presence of test ≠ run.

## Матрица инвентаризации

| Область | Что обнаружить | Где отражать |
|---|---|---|
| Product entrypoint/CLI/UI/API | handlers/routing/registration, operations, flags/required/default, state/visibility/error outcomes | docs/50-*/ и reference |
| Архитектура | targets/modules/exports, dependency/call graph, interfaces, async/cancellation/locking/error propagation | docs/20-architecture/ |
| Data/state | exact fields/keys/types/required/null/default, constraints/index declaration, migrations, read/write/lifecycle/storage/secret policy | docs/20-architecture/data-model/ |
| Features | path entrypoint→operation→result, actual guards/limitations, source symbol and verified range | docs/20-features/ + evidence |
| Environment | manifest versions, packaging, CLI/build/test scripts, dependencies/config precedence and permissions | docs/10-technology, 15-build, 35-configuration |
| Tests | test path/assertion/fixture/target; actual run command/exit/OS/scope | docs/40-development, handbook/context/verification |
| Process | current ADRs, stage/task status, backlog/version decisions, drift | handbook/ |

## Минимальная запись evidence

- ID REQ/FEAT/task или BASE-xxx, конкретная возможность.
- Source path/symbol/line range only if verified, commit/date, связь с entrypoint/caller/registration (не совпадение имени).
- Уровень: declared (объявление), connected (регистрация/вызов), implemented-static (содержательный механизм кодом), verified (фактический тест), partial, absent, unknown. Для runtime exact scope/result.
- Expected contract, observed behavior/limit/gap, linked task/AC.
- AS-IS не обещает рабочую интеграцию всех backend или версию в production.

Partial feature разложить на атомарные [x] и [ ] gaps; in-memory queue enqueue/remove/next уже есть, persistence/recovery/parallelism planned. Не-connected функция — статическая реализация с ограничением, не integrated scenario. Declared field/index не доказательство runtime constraint. Проследи nested definitions, generated registrations и legacy. Если БД нет, опиши actual files/JSON/plist/in-memory; не выдумывай таблицы.

## Без Blueprint

При запросе документации existing project без Blueprint не изобретай TO-BE-функции: создай AS-IS docs + handbook context/evidence/известные ADR, backlog известных проблем и явно помеченных предложений. Если в docs/handbook есть normative target — сохранить. Отметь непроверенные runtime/missing context. Продуктовые контракты и процесс всё равно раздельны.
