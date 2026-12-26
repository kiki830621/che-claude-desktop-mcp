import Foundation

// Entry point for che-claude-desktop-mcp
let server = try await CheClaudeDesktopMCPServer()
await server.run()
