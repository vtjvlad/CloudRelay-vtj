---
title: "Технологии"
status: review
mvp: true
source: "../../.dep/.blueprint/10-technology/README.md"
---

# Технологии

| Область | Выбор MVP |
|---|---|
| macOS GUI | SwiftUI + AppKit, Quick Look, AVFoundation, ImageIO, UTType |
| CLI и TUI | Swift и общие сервисы CloudRelay. Парсер команд, TUI-библиотека и конкретные зависимости уточняются в T-021 |
| Ядро | Swift/Foundation, SwiftPM modules, concurrency actors |
| Движок | Внешний rclone CLI + аутентифицированный loopback RC |
| SSH | Системный OpenSSH, Process adapter, текущие ключи и конфиг |
| Хранилище | Codable JSON, plist для UI, Keychain для управляемых секретов |
| Сборка | Swift Package Manager, XCTest, shell упаковка .app |
| Медиа | Системные декодеры, внешний ffmpeg опционально |

ADR-011: Swift выбран вместо Rust/Go. ADR-012: SQLite не входит в MVP. Делегировано: сохранить macOS 13+ и текущий Swift tools 5.9 как baseline; новые API с availability и fallback, повышение minimum target — отдельное решение.

Набор команд, flags, RC и возможностей backend определяется capability probe конкретной установки; неизвестная способность не обещается. Официальные источники пакетов проверяются в момент установки; runtime конкретного провайдера тестируется отдельно. rclone является внешним источником истины по облачным операциям. Установка FFmpeg не обязательна; отсутствие декодера даёт fallback.

Исходники: [Package.swift](../../Package.swift), [build.sh](../../build.sh), [Sources](../../Sources/RcloneMac). Linux-поддержка будущего Worker пока не гарантируется.

- [Внешние инструменты](external-tools.md)
