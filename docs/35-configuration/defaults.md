---
title: "Значения по умолчанию и границы"
status: review
mvp: true
source: "../../.dep/.blueprint/35-configurations/defaults.md"
---

# Значения по умолчанию и границы

Функциональные defaults общие для GUI, CLI и TUI. Пользователь может менять доступные параметры из любого интерфейса с учётом ограничений Core. Каждый интерфейс задаёт собственные defaults для оформления. Эти начальные значения служат целями для проверки производительности.

| Параметр | Default | Validation / область |
|---|---|---|
| global concurrent jobs / executor | 1 / 1 | integer ≥1; scheduler limits и write locks |
| transfers/checkers/internal retries | 8/16/10 | positive, только поддерживаемые команды, унаследованы из AS-IS |
| job retries/backoff | 1, 2s→60s | safe transient only, ≥0 retries; unsafe manual |
| ssh connect timeout / RC poll | 15s / 1s | timeout positive; poll 0.5–10s, per job |
| conflict policy | Skip | Replace/Keep both явный выбор, destructive confirm |
| route strategy | auto + preview | manual override revalidate; staging explicit, unknown cost visible |
| listing TTL / concurrent thumbnails | 30s / 3 | stale visible, positive budget |
| image/video thumbnail transfer | 16/5 MiB | max fetched bytes per item, fallback |
| RAM/disk thumbnails | 64/512 MiB | bounded and configurable, LRU |
| preview confirm / temp cap | 100 MiB / 2 GiB | large/unknown explicit, quota/free disk check |
| history/log retention | 90 days, 10 backups | pending/unknown exempt, preview cleanup |
| link depth | 16 | cycles blocked, link mutation not target by default |

Системные RC auth/address, log redaction, config binding и destructive checks — управляемые инварианты. Validation error сохраняет последнюю корректную настройку; импорт конфликтов preview/backup. Все defaults versioned и documented.
