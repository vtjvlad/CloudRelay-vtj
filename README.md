# CloudRelay 0.2
Standalone SwiftUI macOS 13+ frontend for installed rclone. Does not replace rclone, rclone-tui or their configs. Build on Mac: `bash build.sh`, then `open dist/CloudRelay.app`. Existing Rclone Mac app remains separate.

Local: choose paths and copy, sync or move. Sync may delete destination files, move may delete source files; confirm or use dry run. Queue accepts copy and dry-run jobs only; it runs sequentially after successful completion, stops on failure. Queue is session-only. Explorer lists folders/files with lsjson; use selected paths as source/destination. Refresh remotes after switching host.

Remote: enter SSH host alias or user@host. Requires trusted host key, noninteractive SSH authentication (BatchMode), installed rclone and configured remotes on VPS. Paths are interpreted on VPS. Local loopback port is forwarded to remote loopback RC port. SSH must stay connected; if remote stop/disconnect is unconfirmed verify the VPS process manually. No persistent detached task or reconnect yet. Do not use local file picker for VPS jobs.

Pause uses SIGSTOP/SIGCONT locally only: long pauses may cause network timeouts. Resume is not guaranteed to preserve the current file upload. Speed limit uses core/bwlimit (e.g. 10M, off). Logs under ~/Library/Logs/RcloneMac. No config migration. Source syntax parsed on Linux; macOS SwiftUI build and live cloud tests require Mac. 
