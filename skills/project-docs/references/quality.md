# Quality gate

Гранулярность определяют независимо реализуемые операции, общие контракты и проверяемые задачи. Критерии глубины заданы во встроенных [шаблонах](structure.md#шаблоны-рабочих-контрактов). Структурный валидатор не заменяет содержательную проверку.

## Содержательная проверка

- Каждый MVP REQ → operation work docs → module/data/interface → AC → task/stage. Каждая сложная подсистема имеет самостоятельные детальные контракты.
- Прочитай ключевые цепочки как разработчик: normal, существенный отказ, cross-module state change. Достаточно ли input/output types, state rules, side effects, errors and recovery, acceptance, чтобы реализовать без догадок?
- Fields/types/defaults/status/IDs/state/capabilities согласованы между feature, architecture, config и UI/API. Blockers явно описаны, а не спрятаны за статусом review.
- AS-IS/TO-BE и implemented-static/verified различимы. [x] имеет source/usage или actual test evidence; open gaps — tasks. Accepted docs не выводятся из code/test факта.
- Stage dependencies/subphases/task IDs/exit criteria, TODO и traceability синхронны. Deferred не silently MVP; никакой выдуманной версии или claims о runtime.
- Docs — контракт, handbook — процесс; фактическая reference docs не подменяет будущие требования.

## Структурная проверка

Вызови скрипт навыка с реальным путём:

    python3 scripts/check_docs.py --root /path/to/project --snapshot-blueprint
    python3 scripts/check_docs.py --root /path/to/project --expect-blueprint-digest <digest>

Первый digest до изменений. Второй запуск проверяет root docs/README и handbook/README, handbook sections, frontmatter, relative links, canonical task rows/checklist IDs/status/evidence, dependency cycles, при наличии traceability task refs и неизменность Blueprint. stdout содержит метрики/errors/warnings. Legacy format: некоторые автоматические проверки могут быть неприменимы, указать это и вручную проверить; не перестраивать accepted format только ради валидатора. Это структурный, не семантический parser.

Сравни git status/diff: исключить неожиданные правки code/tests/versions/Blueprint. Записывай actual test/build command/environment/exit или не выполнялось; не запускать реальные provider/DB/SSH mutations в doc mode. Отчёт в handbook/context/verification.md. Метрики count documents/contracts/tasks с пределом; не выдавай structural coverage за runtime coverage.
