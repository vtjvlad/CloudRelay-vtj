# Чекпоинты реализации MVP

Статусы: [x] закрыт по указанному критерию, [ ] открыт. Чекпоинт — проверяемая граница работ, не просто группа задач. CP-00 означает только завершение статической инвентаризации. Реализация не начинается автоматически из-за существующего кода.

| Gate | Статус | Этап | Задачи | Exit criteria |
|---|---|---|---|---|
| CP-00 | [x] | Инвентаризация | BASE-001 | Сверены 9 Swift files, root manifest/build/version, существующие features включены в TODO, Blueprint неизменен |
| CP-01 | [ ] | E0 Foundation baseline | T-001 | Зафиксирован исходный build/smoke и fixture regression; Domain+interfaces независимы, app собирается; AC-012 частично |
| CP-02 | [ ] | E1 State & profiles | T-002,T-003,T-019 | Atomic JSON migrations/recovery, шесть профилей, Keychain refs, backup/import/export; AC-004,AC-011 |
| CP-03 | [ ] | E1 Local + SSH | T-004 | Два независимых mock nodes + Mac, typed diagnostics/errors, lost connection, secure transport; AC-001 fake/local |
| CP-04 | [ ] | E2 Rclone Manager | T-005,T-006 | Side-by-side version lifecycle и config management, rollback/auth/backup, probe; AC-002,AC-011 |
| CP-05 | [ ] | E2 Command compiler | T-007 | Basic/Advanced/Expert, capability validation, argv, dry run/consent; AC-003 |
| CP-06 | [ ] | E2 Job engine | T-008,T-009,T-010 | Durable scheduler, recovery, deps/locks/retries, UI telemetry/history; AC-005,AC-006 |
| CP-07 | [ ] | E2 Route planner | T-011 | Manual/auto/dag multi-destination stage preview/partial cleanup; AC-007 fake |
| CP-08 | [ ] | E3 Explorer | T-012,T-013,T-014 | Tabs/two panes/4 views, identity+links+batch/drag+Core integration; AC-008,AC-009 |
| CP-09 | [ ] | E3 Media & caching | T-015,T-016 | Bounded thumbnails/preview/metadata, TTL/limits, large-list benchmark; AC-010 и AC-008 performance |
| CP-10 | [ ] | E4 Stabilize/release | T-017,T-018,T-020 | Security/fault tests, permitted real disposable provider matrix, full AC-001–AC-012, actual macOS release build/open, migration/docs/rollback |

## Gate protocol

Каждый gate зависит от предыдущего, даже если отдельные задачи технически могут выполняться независимо. Внутри gate работать только по готовым dependency edges TODO. Для каждого T-xxx:
1. check implementation scope, refactor existing checked baseline items only as required;
2. выполнить оставшиеся подпункты;
3. выполнить соответствующие AC tests, записать command / env / result / fixture scope и evidence;
4. обновить status в TODO и PROGRESS.

Закрытие gate требует: все обязательные T внутри закрыты; tests pass, или ограничение конкретного backend явно проверено и соответствует capability gating; обязательный AC не заменяется неподтверждённым заявлением. Нет test VPS/remote permission → gate blocked на соответствующей интеграционной части (не объявлять done), остальные fake/local проверки можно продолжить. Не повторять destructive команды для тестов на реальных путях.

**Следующий:** CP-01 / T-001. Future Worker/Orchestrator/Server не являются блокерами CP-10.
