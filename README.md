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
- Accessibility permissions for terminal/Claude Code

## Installation

```bash
# Build
cd che-claude-desktop-mcp
swift build -c release

# Binary location
.build/release/CheClaudeDesktopMCP
```

## Claude Desktop Configuration

Add to `~/Library/Application Support/Claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "che-claude-desktop-mcp": {
      "command": "/path/to/che-claude-desktop-mcp/.build/release/CheClaudeDesktopMCP"
    }
  }
}
```

## Permissions

First time use requires granting accessibility permissions:
1. System Settings → Privacy & Security → Accessibility
2. Add your terminal app or Claude Code

## Example Usage

```
"Check if Claude Desktop is running"
"Send this message to Claude Desktop: Hello from the other Claude!"
"Start a new conversation in Claude Desktop"
"Take a screenshot of Claude Desktop"
```

## Security Notes

- Uses AppleScript and System Events for automation
- Requires Accessibility permissions
- Only controls local Claude Desktop app
- No network access or API keys needed

## License

MIT
