---
title: "Этапы разработки"
status: review
mvp: true
source: "../../.dep/.blueprint/80-roadmap/roadmap.md"
---

# Этапы разработки

Порядок работ (не даты и не обещание объёма за срок).

| Этап | Содержание | Зависимости / критерий выхода |
|---|---|---|
| E0 Baseline | Сборка и регрессии текущего приложения, границы общего ядра, точки входа GUI/CLI/TUI | T-001,T-021; smoke общего сценария на fake adapter через три интерфейса, проект терминального контракта |
| E1 Foundation | JSON, Keychain, транспорты, общие профили с оформлением по интерфейсам и диагностика | T-002–T-004,T-019; AC-001,AC-004,AC-011 и строки матрицы AC-013 для этапа |
| E2 Core | Rclone Manager, команды, очередь, мониторинг и маршруты во всех интерфейсах | T-005–T-011; AC-002,AC-003,AC-005–007 на fake/local, SSH smoke и строки матрицы AC-013 для этапа |
| E3 Explorer | Навигация, ссылки, операции, медиа и кэш с терминальными сценариями | T-012–T-016; AC-008–010, интеграция с Core и строки матрицы AC-013 для этапа |
| E4 Stabilize MVP | Безопасность, тестовые endpoints, полная регрессия паритета, миграция и выпуск | T-017,T-018,T-022,T-020; AC-001–013, сборка и smoke всех артефактов на macOS |
| E5 Future Worker | Persistent detached executors, protocol/recovery | Отложено; отдельный blueprint after MVP |
| E6 Future Orchestrator | Distributed scheduling/coordination/automation | Отложено; после Worker contracts |
| E7 Future Server | Optional API/central control, later public/multi-user | Отложено; отдельные ACL/auth/privacy/ops decisions |

## Граница MVP

MVP = E0–E4. Возможность попадает в критерий выхода того этапа, где она появляется в GUI, CLI и TUI. E4 проверяет накопленное покрытие. Правило паритета распространяется на пользовательские функции E5–E7 при их разработке. E5–E7 не являются требованиями готовности первого релиза. При неподтверждённых provider capabilities явно фиксировать условия и ограничения; не удалять требования без ADR. [TODO](mvp-backlog.md), [приёмка](../../docs/40-development/testing.md).
