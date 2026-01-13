import Foundation
import MCP

// Entry point for che-claude-desktop-mcp
let server = try await CheClaudeDesktopMCPServer()
try await server.run()
