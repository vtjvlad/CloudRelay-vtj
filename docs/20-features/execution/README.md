---
title: "FEAT-001 — исполнители"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/execution.md"
---

# FEAT-001 — исполнители

REQ-001. Актор — владелец; вход: Connection/Rclone profile, endpoint, argv. Выход: capability snapshot, process handle/event stream или типизированная ошибка.

**Основной сценарий:** создать Local/SSH профиль (host alias/user/port, identity reference или SSH agent), выбрать версию/config на узле, выполнить диагностику SSH, доступ к binary/config, version/listremotes. Найденные remotes привязаны к конкретному executor/config. Core фиксирует узел в snapshot; Process получает массив argv, SSH адаптер безопасно сериализует аргументы удалённой команды (не произвольный shell). Для поддерживающих RC команд — выделенный loopback port, отдельная random auth, SSH forward только loopback.

**Отказы:** неизвестный host key требует ручной сверки fingerprint, не выключать проверку. Auth/DNS/timeout показывать раздельно. Отсутствие VPS не блокирует Mac. Путь не переносится на иной узел молча. Если SSH потерян до доказанного запуска — ошибка запуска; после possible start без подтверждённого результата — unknownOutcome. Отправка stop не доказывает завершение процесса. Remote pause только по подтверждённой capability; local pause может привести к timeout, не byte resume. При выходе из приложения предложить ожидать/остановить либо явно подтвердить неопределённость удалённого результата. Detached worker отложен.

**Приёмка:** два SSH профиля и Mac возвращают независимые remotes; ошибка одного не сбрасывает другой; special characters в path не исполняются как shell; disconnect после старта не success; local job без VPS. [Контракты](../../20-architecture/contracts.md), [TODO](../../../handbook/roadmap/mvp-backlog.md): T-004, T-008.
