CloudRelay 0.4 source upgrade for 0.3. Run on Mac:
python3 upgrade.py ~/Downloads/CloudRelay-v0.3
cd ~/Downloads/CloudRelay-v0.3-v0.4
bash build.sh
open dist/CloudRelay.app
Original folder is untouched. Script refuses unknown source anchors and existing destination.
Advanced flags: one --flag=value or --boolean per line. Exclude patterns one per line. Managed and risky flags reserved. Queue stores effective extra arguments. Browser: list/grid, current folder search, sorting, selection, history, mkdir, rename, delete with confirmation, upload/download (local engine only), source/destination and path copy. No media previews or remote-to-local download via VPS yet. Browser commands do not use transfer dashboard progress. No actual macOS build or live testing performed; original archive unavailable in this environment, so patch integration is not verified. 
