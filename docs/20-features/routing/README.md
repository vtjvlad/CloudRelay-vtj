---
title: "FEAT-006 — маршруты и multi-destination"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/routing.md"
---

# FEAT-006 — маршруты и multi-destination

REQ-007. Вход: source, destinations 1..N, capability snapshots, ручное предпочтение и staging policy. Выход: RoutePlan DAG, executor на шаг, traffic estimate/unknown, место/квота/риски staging, проверки и cleanup. Владелец подтверждает digest конкретного плана.

| Маршрут | Возможное исполнение при подтверждённых capabilities |
|---|---|
| Mac→Mac / Mac→cloud | Local direct |
| Mac↔VPS | SSH stream или поддерживаемый transport; local path не VPS path |
| VPS→доступный cloud | SSH executor |
| Cloud→Cloud | Узел с доступом к обоим; server-side только если подтверждён |
| VPS A→VPS B / remotes на разных узлах | Проверенный прямой transport или явно разрешённый stage; иначе unavailable |
| Mac→A+B | Один upload на approved stage, затем copy с удалённого executor на A,B; при несовместимости показать альтернативу и реальный traffic |

Планировщик исключает невозможные пути, сравнивает оценку исходящего Mac traffic, выбирает прямой безопасный путь при равенстве, показывает неизвестные размеры/затраты; ручной override revalidate. Нет silent fallback. Запрет циклов, identical endpoints, пересечения, неподтверждённый staging. 

**Сценарий:** Mac folder → VPS staging unique job namespace → Drive + iCloud доступны VPS. Первый шаг upload, потом два dependent copy; verify size/доступный сопоставимый checksum. Cleanup только при доказанном успехе всех обязательных destinations и подтверждённой политике; только собственный stage. Move отдельно удаляет source лишь после проверок всех требуемых destinations и approval.
Partial fail: сохранить завершённые destinations, не удалять source/stage, показать объём/квоту; retry только недостающего либо ручная cleanup после диагностики. При unknown stage/result не чистить автоматически. Однократный upload Mac условен, измерим; без гарантии cloud quotas, server-side copy и фонового выполнения при закрытом Mac.

**Приёмка:** две destinations, один upload (измерение в контролируемой среде), один fail без cleanup, unavailable executor не запускается. [Контракты](../../20-architecture/contracts.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-011,T-017.
