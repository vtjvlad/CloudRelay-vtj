---
title: "Безопасность и отказные контракты"
status: review
mvp: true
source: "../../.dep/.blueprint/30-architecture/security.md"
---

# Безопасность и отказные контракты

Модель угроз: локальный пользователь, внешние provider/VPS и их данные/имена как недоверенный input, credential leaks, shell injection, stale identities, partial mutations, destructive retries, malicious or invalid package and media. Не пытаемся защитить от уже скомпрометированной OS/учётной записи.

| Правило | Обязательное поведение |
|---|---|
| Secrets | Keychain; opaque references. Existing SSH keys/rclone config remain external, no copied secret bytes in JSON/log/export. Redact sensitive flags, URLs, auth output; disable raw sensitive capture. |
| Process boundary | No arbitrary shell, argv typed/literal; remote command safely escaped, validate host/path, no host key bypass, no automatic sudo. User-provided code never executed. |
| RC | Loopback only, unique ephemeral auth/port per attempt, no public bind, no persistent token logs. Failure to secure → no RC or refuse unsupported mode. |
| Destructive | GUI, CLI и TUI используют одни и те же exact endpoints, fresh identity, preview и consent digest. Удаление корня требует отдельного текстового подтверждения. Для unknown outcome требуется ручная проверка. Без обязательного согласия CLI завершает операцию до мутации, в том числе без TTY. |
| Filesystem | Validate names/components; no traversal via archive/stage/links; enforce owned temp roots, restrictive perms, revalidate symlink/broken links before mutate. Cleanup only owned and lease-known resources. |
| Config updates | Explicit change, backup before write, lock and external drift check; no auto overwrite; recover old config on failed update when validated. |
| Install | Verified source/integrity/platform, side-by-side version, no unsigned executable auto-run from arbitrary URL. |
| Access | Respect OS permissions, SSH and backend auth; no privilege expansion; UI shows capability unavailable. |
| Export | No secrets/config bytes by default, preview contents; migrate reference only; import data not executable. |

## Error taxonomy
validation, capabilityUnavailable, authRequired, permissionDenied, hostKeyUntrusted, connectionLost, timeout, processFailed, identityConflict, insufficientSpace, dataCorrupt, cancelled, unknownOutcome. Persist type and certainty; redacted diagnostic + suggested action. Network recovery must not change endpoint, command or config without replan. Per-item partial failures in batch and destination results separate; no rollback claim unless actually performed.

Security checks: injections with quotes/Unicode/newlines, remote host option injection, malicious file paths/links, log secret fixtures, tampered config/installer, stale/duplicate identity, dry-run and destructive revalidation. See [tests](../40-development/testing.md). This is a design contract, not security audit or verified runtime guarantee.
