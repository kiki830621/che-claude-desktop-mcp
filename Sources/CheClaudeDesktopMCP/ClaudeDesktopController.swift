import Foundation
import AppKit

/// Controls Claude Desktop app via AppleScript and Accessibility APIs
actor ClaudeDesktopController {

    // MARK: - App Control

    /// Check if Claude Desktop is running
    func isRunning() -> Bool {
        let apps = NSWorkspace.shared.runningApplications
        return apps.contains { $0.bundleIdentifier == "com.anthropic.claudefordesktop" }
    }

    /// Launch Claude Desktop
    func launch() async throws -> String {
        if isRunning() {
            return "Claude Desktop is already running"
        }

        let script = """
        tell application "Claude" to activate
        delay 1
        return "Claude Desktop launched"
        """

        return try runAppleScript(script)
    }

    /// Bring Claude Desktop to front
    func activate() throws -> String {
        let script = """
        tell application "Claude" to activate
        return "Claude Desktop activated"
        """
        return try runAppleScript(script)
    }

    /// Quit Claude Desktop
    func quit() throws -> String {
        let script = """
        tell application "Claude" to quit
        return "Claude Desktop quit"
        """
        return try runAppleScript(script)
    }

    // MARK: - Message Input

    /// Send a message to Claude Desktop by simulating keyboard input
    func sendMessage(_ message: String) async throws -> String {
        // First activate Claude
        _ = try activate()

        // Small delay to ensure window is focused
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds

        // Use System Events to type the message and press Enter
        let escapedMessage = message
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")

        let script = """
        tell application "System Events"
            tell process "Claude"
                -- Type the message
                keystroke "\(escapedMessage)"
                delay 0.2
                -- Press Enter to send
                keystroke return
            end tell
        end tell
        return "Message sent"
        """

        return try runAppleScript(script)
    }

    /// Send a message using clipboard (better for long/complex messages)
    func sendMessageViaClipboard(_ message: String) async throws -> String {
        // First activate Claude
        _ = try activate()

        try await Task.sleep(nanoseconds: 300_000_000)

        // Copy message to clipboard
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(message, forType: .string)

        // Paste and send
        let script = """
        tell application "System Events"
            tell process "Claude"
                -- Paste from clipboard
                keystroke "v" using command down
                delay 0.3
                -- Press Enter to send
                keystroke return
            end tell
        end tell
        return "Message sent via clipboard"
        """

        return try runAppleScript(script)
    }

    // MARK: - New Conversation

    /// Start a new conversation (Cmd+N)
    func newConversation() async throws -> String {
        _ = try activate()
        try await Task.sleep(nanoseconds: 200_000_000)

        let script = """
        tell application "System Events"
            tell process "Claude"
                keystroke "n" using command down
            end tell
        end tell
        delay 0.5
        return "New conversation created"
        """

        return try runAppleScript(script)
    }

    // MARK: - Window Info

    /// Get Claude Desktop window information
    func getWindowInfo() throws -> String {
        let script = """
        tell application "System Events"
            tell process "Claude"
                set windowList to every window
                set windowInfo to ""
                repeat with w in windowList
                    set windowInfo to windowInfo & "Window: " & (name of w) & linefeed
                    set windowInfo to windowInfo & "Position: " & (position of w as string) & linefeed
                    set windowInfo to windowInfo & "Size: " & (size of w as string) & linefeed
                    set windowInfo to windowInfo & "---" & linefeed
                end repeat
                return windowInfo
            end tell
        end tell
        """

        return try runAppleScript(script)
    }

    /// Get UI element hierarchy (for debugging)
    func getUIElements() throws -> String {
        let script = """
        tell application "System Events"
            tell process "Claude"
                set frontWindow to front window
                set uiDescription to ""

                -- Get basic window info
                set uiDescription to "Window: " & (name of frontWindow) & linefeed

                -- Try to get some UI elements
                try
                    set allGroups to every group of frontWindow
                    set uiDescription to uiDescription & "Groups: " & (count of allGroups) & linefeed
                end try

                try
                    set allButtons to every button of frontWindow
                    set uiDescription to uiDescription & "Buttons: " & (count of allButtons) & linefeed
                    repeat with b in allButtons
                        set uiDescription to uiDescription & "  - " & (description of b) & linefeed
                    end repeat
                end try

                try
                    set allTextAreas to every text area of frontWindow
                    set uiDescription to uiDescription & "Text Areas: " & (count of allTextAreas) & linefeed
                end try

                try
                    set allTextFields to every text field of frontWindow
                    set uiDescription to uiDescription & "Text Fields: " & (count of allTextFields) & linefeed
                end try

                try
                    set allScrollAreas to every scroll area of frontWindow
                    set uiDescription to uiDescription & "Scroll Areas: " & (count of allScrollAreas) & linefeed
                end try

                return uiDescription
            end tell
        end tell
        """

        return try runAppleScript(script)
    }

    // MARK: - Keyboard Shortcuts

    /// Execute a keyboard shortcut
    func pressShortcut(key: String, modifiers: [String]) async throws -> String {
        _ = try activate()
        try await Task.sleep(nanoseconds: 200_000_000)

        var modifierClause = ""
        if !modifiers.isEmpty {
            let modifierList = modifiers.map { "\($0) down" }.joined(separator: ", ")
            modifierClause = " using {\(modifierList)}"
        }

        let script = """
        tell application "System Events"
            tell process "Claude"
                keystroke "\(key)"\(modifierClause)
            end tell
        end tell
        return "Shortcut executed: \(key)"
        """

        return try runAppleScript(script)
    }

    /// Copy current conversation (Cmd+Shift+C typically)
    func copyConversation() async throws -> String {
        _ = try activate()
        try await Task.sleep(nanoseconds: 200_000_000)

        let script = """
        tell application "System Events"
            tell process "Claude"
                keystroke "c" using {command down, shift down}
            end tell
        end tell
        delay 0.3
        return "Copy command sent"
        """

        _ = try runAppleScript(script)

        // Get clipboard content
        if let content = NSPasteboard.general.string(forType: .string) {
            return "Copied content:\n\(content)"
        }
        return "Copy command sent but clipboard is empty"
    }

    // MARK: - Screenshot

    /// Take a screenshot of Claude Desktop window
    func takeScreenshot() async throws -> String {
        _ = try activate()
        try await Task.sleep(nanoseconds: 300_000_000)

        let timestamp = ISO8601DateFormatter().string(from: Date())
            .replacingOccurrences(of: ":", with: "-")
        let filename = "claude_screenshot_\(timestamp).png"
        let path = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop")
            .appendingPathComponent(filename)

        let script = """
        tell application "System Events"
            tell process "Claude"
                set frontWindow to front window
                set windowPosition to position of frontWindow
                set windowSize to size of frontWindow
                set x to item 1 of windowPosition
                set y to item 2 of windowPosition
                set w to item 1 of windowSize
                set h to item 2 of windowSize
            end tell
        end tell

        do shell script "screencapture -R" & x & "," & y & "," & w & "," & h & " '\(path.path)'"
        return "Screenshot saved to: \(path.path)"
        """

        return try runAppleScript(script)
    }

    // MARK: - Helper

    private func runAppleScript(_ source: String) throws -> String {
        var error: NSDictionary?
        let script = NSAppleScript(source: source)

        guard let result = script?.executeAndReturnError(&error) else {
            if let error = error {
                let errorMessage = error[NSAppleScript.errorMessage] as? String ?? "Unknown error"
                throw ClaudeDesktopError.appleScriptError(errorMessage)
            }
            throw ClaudeDesktopError.appleScriptError("Script execution failed")
        }

        return result.stringValue ?? "OK"
    }
}

enum ClaudeDesktopError: Error, LocalizedError {
    case appleScriptError(String)
    case notRunning
    case timeout

    var errorDescription: String? {
        switch self {
        case .appleScriptError(let message):
            return "AppleScript error: \(message)"
        case .notRunning:
            return "Claude Desktop is not running"
        case .timeout:
            return "Operation timed out"
        }
    }
}
