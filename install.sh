#!/usr/bin/env bash
set -euo pipefail

VAULT_PATH=""
DEBOUNCE=180
POLL=20
AGENT_BIN="$(command -v agy || echo "$HOME/.local/bin/agy")"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --vault) VAULT_PATH="$2"; shift 2 ;;
    --debounce) DEBOUNCE="$2"; shift 2 ;;
    --poll) POLL="$2"; shift 2 ;;
    --agent) AGENT_BIN="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

if [[ -z "$VAULT_PATH" ]]; then
  read -rp "Enter full path to your Obsidian vault: " VAULT_PATH
fi

VAULT_PATH="$(realpath -m "${VAULT_PATH/#\~/$HOME}")"
mkdir -p "$VAULT_PATH/00_Inbox" "$VAULT_PATH/10_MOCs" "$VAULT_PATH/20_Projects" "$VAULT_PATH/30_Knowledge" "$VAULT_PATH/40_Resources" "$VAULT_PATH/90_Archives" "$VAULT_PATH/99_Assets"

if [[ ! -f "$VAULT_PATH/STYLE_GUIDE.md" ]]; then
  cp "$(dirname "$0")/STYLE_GUIDE.example.md" "$VAULT_PATH/STYLE_GUIDE.md"
  echo "Created starter STYLE_GUIDE.md in $VAULT_PATH"
fi

mkdir -p "$HOME/.local/bin" "$HOME/.config/mindloom" "$HOME/.config/systemd/user"
cp "$(dirname "$0")/kb_autoformat.py" "$HOME/.local/bin/mindloom.py"
chmod +x "$HOME/.local/bin/mindloom.py"

cat > "$HOME/.config/mindloom/config.json" <<EOF
{
  "vault_path": "$VAULT_PATH",
  "agent_bin": "$AGENT_BIN",
  "debounce_seconds": $DEBOUNCE,
  "poll_seconds": $POLL
}
EOF

cat > "$HOME/.config/systemd/user/mindloom.service" <<EOF
[Unit]
Description=MindLoom — Obsidian Background AI Auto-Formatter
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 $HOME/.local/bin/mindloom.py
Restart=on-failure
RestartSec=15
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now mindloom.service
echo "MindLoom installed and running for: $VAULT_PATH"
