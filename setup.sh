#!/bin/bash
# Setup script for the hardened lldb-mcp server.
# Creates a venv, installs dependencies, and registers the server
# with Claude Code at user scope so it's available in every session.
# Claude spawns it as a child process and tears it down on exit.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SERVER_SCRIPT="$SCRIPT_DIR/lldb_mcp.py"
VENV_DIR="$SCRIPT_DIR/.venv"

if [ ! -f "$SERVER_SCRIPT" ]; then
    echo "Error: lldb_mcp.py not found at $SERVER_SCRIPT"
    exit 1
fi

# Create venv if it doesn't exist
if [ ! -d "$VENV_DIR" ]; then
    echo "Creating virtual environment..."
    python3 -m venv "$VENV_DIR"
fi

# Install/upgrade mcp package in the venv
echo "Installing mcp package in venv..."
"$VENV_DIR/bin/pip" install --quiet --upgrade mcp

# Register with Claude Code at user scope, using the venv's python
echo "Registering lldb-mcp server with Claude Code..."
claude mcp add --transport stdio --scope user lldb -- "$VENV_DIR/bin/python3" "$SERVER_SCRIPT"

echo ""
echo "Done. The lldb MCP server will be available in all new Claude Code sessions."
echo ""
echo "To customize the lldb binary path, set LLDB_MCP_LLDB_PATH before launching Claude:"
echo "  export LLDB_MCP_LLDB_PATH=/usr/local/bin/lldb"
echo ""
echo "To remove: claude mcp remove --scope user lldb"
