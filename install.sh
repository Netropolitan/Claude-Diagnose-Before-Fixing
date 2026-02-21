#!/usr/bin/env bash
set -euo pipefail

COMMAND_DIR="$HOME/.claude/commands"
COMMAND_URL="https://raw.githubusercontent.com/Netropolitan/Claude-Diagnose/main/command/diagnose.md"

echo "Installing /diagnose command for Claude Code..."

# Create commands directory
mkdir -p "$COMMAND_DIR"

# Download the command file
if command -v curl &>/dev/null; then
  curl -fsSL "$COMMAND_URL" -o "$COMMAND_DIR/diagnose.md"
elif command -v wget &>/dev/null; then
  wget -qO "$COMMAND_DIR/diagnose.md" "$COMMAND_URL"
else
  echo "Error: curl or wget is required to install."
  exit 1
fi

echo "  Command installed to $COMMAND_DIR/diagnose.md"
echo ""
echo "Done! Restart Claude Code, then use /diagnose to get started."
