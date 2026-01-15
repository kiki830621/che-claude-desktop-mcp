# che-claude-desktop-mcp

Control Claude Desktop via AppleScript - use Claude to deal with Claude! 🤖

## Concept

This MCP server allows one Claude instance (e.g., Claude Code) to control another Claude instance (Claude Desktop) through macOS automation. No API key required - pure local automation.

## Features

| Tool | Description |
|------|-------------|
| `claude_is_running` | Check if Claude Desktop is running |
| `claude_launch` | Launch Claude Desktop |
| `claude_activate` | Bring Claude Desktop to front |
| `claude_quit` | Quit Claude Desktop |
| `claude_new_conversation` | Start a new conversation (Cmd+N) |
| `claude_send_message` | Send a message by typing |
| `claude_send_long_message` | Send via clipboard (for complex text) |
| `claude_copy_conversation` | Copy conversation (Cmd+Shift+C) |
| `claude_screenshot` | Take screenshot of Claude Desktop |
| `claude_shortcut` | Execute any keyboard shortcut |
| `claude_get_window_info` | Get window position/size |
| `claude_get_ui_elements` | Debug UI hierarchy |

## Requirements

- macOS 13.0+
- Claude Desktop installed
- Xcode Command Line Tools (for building)

## Installation

### 1. Clone and Build

```bash
# Clone the repository
git clone https://github.com/kiki830621/che-claude-desktop-mcp.git
cd che-claude-desktop-mcp

# Build release version
swift build -c release

# Verify the binary exists
ls -la .build/release/CheClaudeDesktopMCP
```

### 2. Configure (Choose One)

#### Option A: For Claude Desktop

Edit `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "che-claude-desktop-mcp": {
      "command": "/path/to/che-claude-desktop-mcp/.build/release/CheClaudeDesktopMCP"
    }
  }
}
```

#### Option B: For Claude Code (CLI)

```bash
# Copy to ~/bin and add to Claude Code
# --scope user    : available across all projects (stored in ~/.claude.json)
# --transport stdio: local binary execution via stdin/stdout
# --              : separator between claude options and the command
mkdir -p ~/bin
cp .build/release/CheClaudeDesktopMCP ~/bin/
claude mcp add --scope user --transport stdio che-claude-desktop-mcp -- ~/bin/CheClaudeDesktopMCP
```

> **💡 Tip:** Always install the binary to a local directory like `~/bin/`. Avoid placing it in cloud-synced folders (Dropbox, iCloud, OneDrive) as file sync operations can cause MCP connection timeouts.

### 3. Grant Accessibility Permissions

**This step is required for the MCP to control Claude Desktop.**

1. Open System Settings:
   ```bash
   open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
   ```

2. Click the 🔒 lock icon and enter your password

3. Click **+** button and add these apps:

   | App | Path |
   |-----|------|
   | **CheClaudeDesktopMCP** | `/path/to/che-claude-desktop-mcp/.build/release/CheClaudeDesktopMCP` |
   | **Claude.app** | `/Applications/Claude.app` |
   | **Terminal** (if using Claude Code) | `/Applications/Utilities/Terminal.app` |
   | **iTerm** (if using iTerm) | `/Applications/iTerm.app` |

   > **Tip**: Press `Cmd+Shift+G` in the file picker to paste paths directly.

4. Ensure all toggles are **ON** ✅

### 4. Restart

For Claude Desktop:
```bash
osascript -e 'quit app "Claude"' && sleep 2 && open -a "Claude"
```

For Claude Code:
```bash
# Start a new Claude Code session
claude
```

## Usage Examples

### In Claude Desktop
```
"Check if Claude Desktop is running"
"Start a new conversation in Claude Desktop"
"Send 'Hello!' to Claude Desktop"
```

### In Claude Code
```
"Use claude_is_running to check Claude Desktop status"
"Use claude_new_conversation to open a new chat"
"Use claude_send_long_message to send 'Hello from Claude Code!'"
```

## Troubleshooting

### "Server disconnected" error
- Make sure the binary was built successfully
- Check that `waitUntilCompleted()` is in the `run()` method

### "不允許輔助取用" (Accessibility not allowed)
- Add the MCP binary to System Settings → Privacy & Security → Accessibility
- Also add your terminal app (Terminal.app or iTerm) if using Claude Code
- Restart after adding permissions

### Commands timing out
- Ensure Claude Desktop is running and visible
- Check that all required apps have Accessibility permissions

### Claude Code doesn't see the tools
- Verify `~/.claude/settings.json` has the correct path
- Start a new Claude Code session after configuration changes

## Technical Details

- Built with Swift and [MCP Swift SDK](https://github.com/modelcontextprotocol/swift-sdk) v0.10.0
- Uses `NSAppleScript` and System Events for automation
- Runs as stdio transport MCP server

## License

MIT

## Author

Created by Che Cheng ([@kiki830621](https://github.com/kiki830621))
