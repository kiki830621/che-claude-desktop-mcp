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

### 2. Configure Claude Desktop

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

Replace `/path/to/` with your actual path.

### 3. Grant Accessibility Permissions

**This step is required for the MCP to control Claude Desktop.**

1. Open System Settings:
   ```bash
   open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
   ```

2. Click the 🔒 lock icon and enter your password

3. Click **+** button

4. Press `Cmd+Shift+G` and paste the path to the binary:
   ```
   /path/to/che-claude-desktop-mcp/.build/release/CheClaudeDesktopMCP
   ```

5. Select `CheClaudeDesktopMCP` and ensure the toggle is **ON** ✅

6. Also add **Claude.app** from `/Applications/Claude.app` if not already added

### 4. Restart Claude Desktop

```bash
osascript -e 'quit app "Claude"' && sleep 2 && open -a "Claude"
```

## Usage Examples

In Claude Desktop, you can now use commands like:

```
"Check if Claude Desktop is running"
"Get Claude Desktop window info"
"Start a new conversation in Claude Desktop"
"Send 'Hello from MCP!' to Claude Desktop"
"Take a screenshot of Claude Desktop"
```

## Troubleshooting

### "Server disconnected" error
- Make sure the binary was built successfully
- Check that `waitUntilCompleted()` is in the `run()` method

### "不允許輔助取用" (Accessibility not allowed)
- Add the MCP binary to System Settings → Privacy & Security → Accessibility
- Restart Claude Desktop after adding permissions

### Commands timing out
- Ensure Claude Desktop is running and visible
- Check that both Claude.app and CheClaudeDesktopMCP have Accessibility permissions

## Technical Details

- Built with Swift and [MCP Swift SDK](https://github.com/modelcontextprotocol/swift-sdk) v0.10.0
- Uses `NSAppleScript` and System Events for automation
- Runs as stdio transport MCP server

## License

MIT

## Author

Created by Che Cheng ([@kiki830621](https://github.com/kiki830621))
