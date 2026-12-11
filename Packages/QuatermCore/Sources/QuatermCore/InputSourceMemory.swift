/// Remembers the input source the user had before the terminal switched it to an ASCII one,
/// so it can be put back when the user leaves the terminal. Sources are named by their IDs.
public struct InputSourceMemory: Equatable, Sendable {
    /// The source in use before the terminal first took the keyboard. Kept across re-entries
    /// (coming back from Preferences or an alert) until the user leaves the terminal.
    public private(set) var saved: String?
    private var selected: String?

    public init() {}

    /// Called when the terminal takes the keyboard. Returns whether the ASCII source must be selected.
    public mutating func enter(current: String, ascii: String) -> Bool {
        if saved == nil { saved = current }
        selected = ascii
        return current != ascii
    }

    /// Called when the user leaves the terminal. Returns the source to put back, or nil when
    /// nothing should change: the terminal never switched, the user picked another source
    /// in the terminal (their choice wins), or the source is already the saved one.
    public mutating func leave(current: String) -> String? {
        defer { self = Self() }
        guard let saved, let selected, current == selected, saved != current else { return nil }
        return saved
    }
}
