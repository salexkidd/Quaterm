import Carbon

/// Thin wrapper over Text Input Sources: the keyboard input source is shared by the whole Mac.
@MainActor
enum InputSource {
    static var currentID: String? { id(of: TISCopyCurrentKeyboardInputSource().takeRetainedValue()) }

    /// The ASCII-capable source the user used last (ABC, or the Roman mode of a Japanese IME).
    static var asciiID: String? { id(of: TISCopyCurrentASCIICapableKeyboardInputSource().takeRetainedValue()) }

    static func select(id: String) {
        let filter = [kTISPropertyInputSourceID as String: id] as CFDictionary
        guard let sources = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource],
            let source = sources.first
        else { return }
        TISSelectInputSource(source)
    }

    private static func id(of source: TISInputSource) -> String? {
        guard let pointer = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return nil }
        return Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue() as String
    }
}
