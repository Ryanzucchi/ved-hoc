#!/bin/bash

# Deprecated compatibility entry point.
# The active engine is bridge.py, which writes only
# ~/.config/hypr/conf/visualfx.lua and never edits the user's base Lua files.
export LC_NUMERIC=C

LOG_FILE="/tmp/visualfx.log"
PLUGIN_DIR="$HOME/.config/noctalia/plugins/visualfx"

echo "[$(date)] bridge.sh is deprecated; forwarding read-only-safe calls: $*" >> "$LOG_FILE"

if [ "$1" = "hypr_vitral" ]; then
    IFS=',' read -r tex col mix <<< "$2"
    python3 "$PLUGIN_DIR/bridge.py" sync "activeTexture=${tex:-grain},shaderColor=${col:-#ffffff},shaderColorMix=${mix:-0.0}"
    exit $?
fi

echo "[$(date)] Refused legacy direct edit command: $*" >> "$LOG_FILE"
exit 0
