---
title: "FEAT-005 — очередь и мониторинг"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/tasks.md"
---

# FEAT-005 — очередь и мониторинг

REQ-005,REQ-006. Input: утверждённый Task snapshot/RoutePlan. Output: persistent Job, attempts, events и итог. Actor — владелец или Explorer.

## Состояния и правила
draft → queued → waitingDependencies/ready → starting → running → succeeded/failed/cancelled/unknownOutcome. Дополнительные: pauseRequested → paused → running, stopRequested → cancelled/failed/unknownOutcome, retryWaiting → ready, blocked. Отдельный Attempt ID. Exit success + checks плана = succeeded. Отмена не обещает rollback. После restart active states → recovery → доказанный итог либо unknownOutcome; не повторять вслепую. Slot и durable starting intent записываются до Process.start.

- Default maxConcurrent=1, пользователь может увеличить; per-executor limit; priority и FIFO при равенстве. Locks на пересекающиеся mutating endpoints и config operations; неизвестная независимость = сериализация.
- DAG без циклов; successful dependency открывает потомка, прочие terminal/unknown блокируют; ручная диагностика/перепланирование.
- Pause/resume/stop доступны в рамках capabilities; request и acknowledgement раздельны. Restart — новый attempt, не обещание byte resume.
- Default 1 auto job retry для доказанно transient, безопасно повторяемой операции; configurable backoff 2s→60s. rclone internal retries отдельно. Destructive/unknown требуют проверки и нового consent; не автоматически.
- RC polling default 1s per job, bounded samples. Logs streamed, sanitized. Missing total/ETA = unknown. Ошибка RC не значит ошибку процесса; не рисовать 100% до подтверждённого результата.
- History: executor, snapshot, submitted/started/finished, attempts, bytes/elapsed/peak/average при наличии, per-file stats, exit/outcome и log ref. Отчёт содержит частичный результат и ошибку.
- Exit приложения: warn, ожидать/остановить; flush durable queue. Persistent Worker не MVP.

**Приёмка:** concurrency cap, зависимость и fail blocked; crash после start без доказанного итога не дублирует job; transient safe copy retry; sync после disconnect требует manual; история после restart; telemetry failure отделён от outcome. [Модель](../../20-architecture/data-model.md), [контракты](../../20-architecture/contracts.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-008,T-009,T-010,T-017.

## Таблица переходов состояния

| Состояние | Событие | Следующее / побочный эффект |
|---|---|---|
| draft | validate + consent | queued; immutable snapshot persisted |
| queued / waitingDependencies | prerequisites successful, slot/locks available | ready; без исполнения до slot |
| ready | reserve slot + durable start intent | starting |
| starting | process start acknowledged | running; сохранить attempt handle |
| starting | definite start error | failed или retryWaiting при safe transient |
| running | pause requested и capability yes | pauseRequested → paused только при подтверждении, иначе running + control error |
| paused | resume request with acknowledgement | running |
| running/paused | stop request | stopRequested; не terminal до подтверждённого завершения |
| running / stopRequested | exit result + verification | succeeded / failed / cancelled; высвобождение locks при definitive outcome |
| starting/running/stopRequested | disconnect/lost evidence | unknownOutcome; dependent jobs blocked, safety lock retained до resolution |
| failed | policy permits retry | retryWaiting → ready после backoff; new attempt |
| active after restart | load durable state | recovery → definitive outcome либо unknownOutcome |
| unknownOutcome | user verifies result | разрешить окончательный результат с evidence; при необходимости новый проверенный job |
| queued / waitingDependencies | user cancels | cancelled; ни одного attempt |
| waitingDependencies | predecessor failed/unknown/cancelled | blocked; явный replan или разрешение зависимости |

Недопустимые переходы отклоняются; terminal results не переписываются без отдельной resolution record. Unknown job safety lock ограничен его потенциальными mutating endpoints; локальные несвязанные задачи продолжаются.

- [Постановка задачи в очередь](submit.md)

- [Восстановление состояния задачи](recover.md)

- [Управление активной задачей](control.md)

- [Наблюдение и история задачи](observe.md)
