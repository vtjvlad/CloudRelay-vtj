---
title: "FEAT-008 — мультимедиа и previews"
status: review
mvp: true
source: "../../../.dep/.blueprint/20-features/media.md"
---

# FEAT-008 — мультимедиа и previews

REQ-010. Input: квалифицированная FileEntry, identity/version и пользовательское действие. Output: thumbnail/preview/metadata или placeholder с причиной. Explorer запрашивает только видимые/near-visible элементы; list loading не ждёт thumbnails.

- Local: native URL/metadata, ImageIO/AVFoundation/QuickLook. Remote: поддерживаемый range/cat ограниченными блоками или отдельная временная копия; используемый codec/seek backend проверяется; не обещать поддержку всех форматов. FFmpeg опциональный локальный decoder с ограниченным file input, без выполнения скачанного содержимого.
- Фото/видео thumbnails max 320px, параллелизм 3, memory cache 64 MiB (начальные defaults). Remote thumbnail предварительный бюджет 16 MiB image, 5 MiB video; при неподдерживаемом range/format — generic icon, отдельное explicit preview.
- Quick Look: Space/open, локальный файл без копии; remote скачать с consent если большой/неизвестный размер; default threshold 100 MiB. Проверять disk capacity, прогресс, cancellation; preview private temp dir, remove after close/app startup only owned expired files. Directory preview = summary; не скачивать целую папку без явного выбора.
- Metadata: name/type/size/mtime, доступные media properties/EXIF по запросу; unknown показан явно. Не загружать полный объект автоматически для метаданных.
- Cache keys: endpoint/config identity + provider ID/path + size/mtime/version + rendition. Cache listing TTL 30s, stale при offline, mutate invalidates relevant parents; bitrate and visibility control. Disk thumbnail cap 512 MiB, temp preview cap 2 GiB, configurable; LRU eviction only owned inactive cache. Не считать cloud file изменённым по одному path; вручную refresh.
- При out-of-space/offline/cancel/codec error освобождать временный ресурс, показывать retry/icon; нельзя блокировать навигацию; не смешивать кэши разных profiles. Предзагрузка не запускает полные download jobs.

Приёмка: thumbnails фото и видео (local и поддерживаемый remote), Quick Look remote cancel/error/large consent, передача по range budget, кеш invalidated при смене identity, cache cleanup не затрагивает пользовательские файлы. [TODO](../../../handbook/roadmap/mvp-backlog.md): T-015,T-016.
