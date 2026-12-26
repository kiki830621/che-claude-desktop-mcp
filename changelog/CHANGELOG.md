# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- MCP 2026-07-28, next to the older versions.

### Changed

- **macOS 15 is required**, because swift-sdk 1.0 needs it.
- An idle server no longer wakes up. It used to look for input every 10 ms, once for each open client session.
- swift-sdk 1.x through [che-mcp-kit-swift](https://github.com/PsychQuant/che-mcp-kit-swift), and Swift 6 language mode. Building needs Swift 6.2.3.

## [0.1.0] - 2026-01-13

### Added
- Initial release: Control Claude Desktop via AppleScript
- 12 MCP tools for Claude Desktop automation:
  - `claude_is_running` - Check running status
  - `claude_launch` - Launch app
  - `claude_activate` - Bring to front
  - `claude_quit` - Quit app
  - `claude_new_conversation` - Create new conversation
  - `claude_send_message` - Send message via keyboard
  - `claude_send_long_message` - Send via clipboard
  - `claude_copy_conversation` - Copy conversation
  - `claude_screenshot` - Take screenshot
  - `claude_shortcut` - Execute keyboard shortcuts
  - `claude_get_window_info` - Get window info
  - `claude_get_ui_elements` - Debug UI hierarchy

### Technical Notes
- Built with Swift and MCP Swift SDK v0.10.0
- Uses NSAppleScript and System Events for automation
- Requires macOS 13.0+ and Accessibility permissions
- No API key required - pure local automation
