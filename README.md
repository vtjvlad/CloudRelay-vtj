# CloudRelay 0.3 — UI refresh
Standalone SwiftUI macOS 13+ frontend for installed rclone. Does not replace rclone, rclone-tui or their configs. Build on Mac: `bash build.sh`, then `open dist/CloudRelay.app`. Existing Rclone Mac app remains separate.

Local: choose paths and copy, sync or move. Sync may delete destination files, move may delete source files; confirm or use dry run. Queue accepts copy and dry-run jobs only; it runs sequentially after successful completion, stops on failure. Queue is session-only. Explorer lists folders/files with lsjson; use selected paths as source/destination. Refresh remotes after switching host.

Remote: enter SSH host alias or user@host. Requires trusted host key, noninteractive SSH authentication (BatchMode), installed rclone and configured remotes on VPS. Paths are interpreted on VPS. Local loopback port is forwarded to remote loopback RC port. SSH must stay connected; if remote stop/disconnect is unconfirmed verify the VPS process manually. No persistent detached task or reconnect yet. Do not use local file picker for VPS jobs.

Pause uses SIGSTOP/SIGCONT locally only: long pauses may cause network timeouts. Resume is not guaranteed to preserve the current file upload. Speed limit uses core/bwlimit (e.g. 10M, off). Logs under ~/Library/Logs/RcloneMac. No config migration. Source syntax parsed on Linux; macOS SwiftUI build and live cloud tests require Mac. 

## v0.3 visual refresh
- New adaptive light/dark interface with iris, blue and teal accents, consistent rounded surfaces and sidebar navigation.
- Reworked transfer route editor, telemetry cards, throughput chart, active-file rows, queue, browser, logs and settings.
- Start, stop, pause and queue actions remain visible in the fixed bottom bar of the Transfer page.
- ETA is formatted in hours/minutes/seconds, and per-file byte counts and peak speed are shown.
- Explorer source/destination selection is disabled while a job is active; local source picker is disabled when an SSH host is selected. Identical paths cannot be started or queued.
- Engine.swift is the exact unchanged engine/model portion of the v0.2 release. App icon and bundle identifier are unchanged. No changes to rclone configuration or rclone-tui.
- Extract this release into its own folder to retain the earlier source/build. Building in this folder does not install or overwrite an app in /Applications.
- Validation: Swift parser, package manifest, shell syntax, archive integrity and byte-for-byte comparison of engine, icon and package manifest. No macOS SDK available in Linux, so SwiftUI type-checking, visual rendering, and live cloud operation remain unverified.

[rclone-tui/](rclone-tui/rclone-tui.md)