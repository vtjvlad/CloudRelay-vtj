#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
base="$HOME/.local/share/rclone-tui"
mkdir -p "$base" "$HOME/.local/bin"
python3 -m venv "$base/venv"
"$base/venv/bin/python" -m pip install 'rich>=13,<15'
cp rclone-tui.py "$base/main.py"
cat > "$HOME/.local/bin/rclone-tui" <<'EOF'
#!/bin/sh
exec "$HOME/.local/share/rclone-tui/venv/bin/python" "$HOME/.local/share/rclone-tui/main.py" "$@"
EOF
chmod +x "$HOME/.local/bin/rclone-tui"
printf 'Installed: %s\n' "$HOME/.local/bin/rclone-tui"
printf 'If necessary, add ~/.local/bin to PATH.\n'
