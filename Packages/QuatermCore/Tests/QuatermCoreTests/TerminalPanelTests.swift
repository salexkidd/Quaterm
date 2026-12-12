import AppKit
import Testing

@testable import QuatermCore

@MainActor
struct TerminalPanelTests {
    /// Half-way through the slide the panel overlaps the menu bar; it must stay where it was put.
    @Test func keepsAFrameThatOverlapsTheMenuBar() {
        let panel = TerminalPanel(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: true)
        let screen = NSScreen.screens.first
        let top = screen?.frame.maxY ?? 1000
        let sliding = NSRect(x: 0, y: top - 100, width: 400, height: 300)
        #expect(panel.constrainFrameRect(sliding, to: screen) == sliding)
    }
}
