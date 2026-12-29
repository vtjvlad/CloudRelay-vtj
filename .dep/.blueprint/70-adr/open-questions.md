---
title: "Открытые и отложенные вопросы"
status: review
---

# Открытые и отложенные вопросы

| Вопрос | Статус и следующая точка |
|---|---|
| Persistent Worker / protocol / detached execution | отложено ADR-004; после MVP определять transport/auth/reconnection/remote storage и deployment |
| Orchestrator / расписания / распределённое управление | отложено ADR-004; после Worker определить coordination |
| Central Server/API, публичный и multi-user | отложено ADR-004 и ADR-006; отдельные решения по identity, ACL, tenancy, distribution/signing |
| Реальные rclone versions/flags/providers, supported link/range/remote operations | разрешается T-005/T-016/T-018 через capability probe и тестовые endpoints; не предполагать универсальность; release gate |
| Синтаксис CLI, схема вывода, TUI-библиотека и раскладка клавиш | уточнить в T-021 до реализации терминальных операций. [Контракт](../50-user/terminal.md) задаёт функциональное поведение и границы |
| Точные Swift API и оптимизация | делегировано, уточнить в реализации при сохранении проектных контрактов и AC |
| Утверждение итогового Blueprint | ожидает решения владельца; до этого не считать спецификацию принятой |

Интервью завершено по ответам из ветки `skls`. Q-001–Q-015 закрыты решениями владельца или делегированы; см. [архив](../prompt.md). Делегированные решения подробно раскрыты в [архитектуре](../30-architecture/README.md), [настройках](../35-configurations/defaults.md) и [приёмке](../40-development-guidelines/testing.md).
