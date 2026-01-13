import Foundation
import MCP

/// MCP Server for controlling Claude Desktop
class CheClaudeDesktopMCPServer {
    private let server: Server
    private let transport: StdioTransport
    private let controller: ClaudeDesktopController
    private let tools: [Tool]

    init() async throws {
        self.controller = ClaudeDesktopController()
        self.transport = StdioTransport()
        self.server = Server(
            name: "che-claude-desktop-mcp",
            version: "0.1.0",
            capabilities: .init(tools: .init())
        )

        self.tools = [
            Tool(
                name: "claude_is_running",
                description: "Check if Claude Desktop is currently running",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_launch",
                description: "Launch Claude Desktop application",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_activate",
                description: "Bring Claude Desktop window to front",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_quit",
                description: "Quit Claude Desktop application",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_new_conversation",
                description: "Start a new conversation in Claude Desktop (Cmd+N)",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_send_message",
                description: "Send a message to Claude Desktop. The message will be typed and Enter pressed.",
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "message": .object([
                            "type": .string("string"),
                            "description": .string("The message to send to Claude")
                        ])
                    ]),
                    "required": .array([.string("message")])
                ])
            ),
            Tool(
                name: "claude_send_long_message",
                description: "Send a long message via clipboard (better for complex text with special characters)",
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "message": .object([
                            "type": .string("string"),
                            "description": .string("The message to send to Claude")
                        ])
                    ]),
                    "required": .array([.string("message")])
                ])
            ),
            Tool(
                name: "claude_get_window_info",
                description: "Get Claude Desktop window information (position, size)",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_get_ui_elements",
                description: "Get UI element hierarchy for debugging",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_copy_conversation",
                description: "Copy current conversation to clipboard (Cmd+Shift+C)",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_screenshot",
                description: "Take a screenshot of Claude Desktop window, saved to Desktop",
                inputSchema: .object([:])
            ),
            Tool(
                name: "claude_shortcut",
                description: "Execute a keyboard shortcut in Claude Desktop",
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "key": .object([
                            "type": .string("string"),
                            "description": .string("The key to press (e.g., 'n', 'c', 'v')")
                        ]),
                        "modifiers": .object([
                            "type": .string("array"),
                            "items": .object(["type": .string("string")]),
                            "description": .string("Modifier keys: 'command', 'shift', 'option', 'control'")
                        ])
                    ]),
                    "required": .array([.string("key")])
                ])
            )
        ]

        await registerHandlers()
    }

    private func registerHandlers() async {
        // Register ListTools handler
        await server.withMethodHandler(ListTools.self) { [tools] _ in
            ListTools.Result(tools: tools)
        }

        // Register CallTool handler
        await server.withMethodHandler(CallTool.self) { [weak self] params in
            guard let self = self else {
                return CallTool.Result(content: [.text("Server unavailable")], isError: true)
            }
            return await self.handleToolCall(name: params.name, arguments: params.arguments ?? [:])
        }
    }

    private func handleToolCall(name: String, arguments: [String: Value]) async -> CallTool.Result {
        do {
            let result: String

            switch name {
            case "claude_is_running":
                let running = await controller.isRunning()
                result = running ? "Claude Desktop is running" : "Claude Desktop is NOT running"

            case "claude_launch":
                result = try await controller.launch()

            case "claude_activate":
                result = try await controller.activate()

            case "claude_quit":
                result = try await controller.quit()

            case "claude_new_conversation":
                result = try await controller.newConversation()

            case "claude_send_message":
                guard let message = arguments["message"]?.stringValue else {
                    return CallTool.Result(content: [.text("Missing 'message' parameter")], isError: true)
                }
                result = try await controller.sendMessage(message)

            case "claude_send_long_message":
                guard let message = arguments["message"]?.stringValue else {
                    return CallTool.Result(content: [.text("Missing 'message' parameter")], isError: true)
                }
                result = try await controller.sendMessageViaClipboard(message)

            case "claude_get_window_info":
                result = try await controller.getWindowInfo()

            case "claude_get_ui_elements":
                result = try await controller.getUIElements()

            case "claude_copy_conversation":
                result = try await controller.copyConversation()

            case "claude_screenshot":
                result = try await controller.takeScreenshot()

            case "claude_shortcut":
                guard let key = arguments["key"]?.stringValue else {
                    return CallTool.Result(content: [.text("Missing 'key' parameter")], isError: true)
                }
                var modifiers: [String] = []
                if let modArray = arguments["modifiers"]?.arrayValue {
                    modifiers = modArray.compactMap { $0.stringValue }
                }
                result = try await controller.pressShortcut(key: key, modifiers: modifiers)

            default:
                return CallTool.Result(content: [.text("Unknown tool: \(name)")], isError: true)
            }

            return CallTool.Result(content: [.text(result)])

        } catch {
            return CallTool.Result(content: [.text("Error: \(error.localizedDescription)")], isError: true)
        }
    }

    func run() async throws {
        try await server.start(transport: transport)
        await server.waitUntilCompleted()
    }
}

// Extension to get string value from MCP Value
extension Value {
    var stringValue: String? {
        if case .string(let s) = self {
            return s
        }
        return nil
    }

    var arrayValue: [Value]? {
        if case .array(let arr) = self {
            return arr
        }
        return nil
    }
}
