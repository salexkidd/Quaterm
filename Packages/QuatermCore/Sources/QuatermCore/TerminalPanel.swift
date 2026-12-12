import AppKit

/// Borderless panel that can take keyboard focus and slide past the screen edge.
public final class TerminalPanel: NSPanel {
    override public var canBecomeKey: Bool { true }
    override public var canBecomeMain: Bool { true }

    /// AppKit moves a window that overlaps the menu bar to just below it. It does so on every
    /// step of the slide, which puts the panel at its final position from the first frame.
    override public func constrainFrameRect(_ frameRect: NSRect, to _: NSScreen?) -> NSRect { frameRect }
}
