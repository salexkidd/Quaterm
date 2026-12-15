import Foundation

/// Values that never change at runtime. Defaults for user settings live here too.
public enum Constants {
    public static let defaultHeightRatio = 0.4
    public static let heightRatioRange = 0.2...1.0
    public static let resizeStep = 0.05

    public static let defaultAnimationDuration = 0.2
    public static let animationDurationRange = 0.0...1.0

    public static let defaultScrollbackLines = 10_000
    public static let scrollbackLinesRange = 100...1_000_000
    /// Ghostty stops at whichever scrollback limit (bytes or lines) it hits first,
    /// so the byte limit is raised in step with the line limit.
    // ponytail: fixed per-line budget; measure real usage if very wide terminals hit the byte cap first
    public static let scrollbackBytesPerLine = 16_384

    public static let defaultNotifyMinSeconds = 10
    public static let notifyMinSecondsRange = 0...3600

    public static let tabBarHeight = 28.0

    /// libghostty-spm's default config uses 14 pt.
    public static let defaultFontSize = 14.0
    public static let fontSizeRange = 6.0...72.0

    /// Background opacity while "translucent" is on.
    public static let defaultTranslucentOpacity = 0.8
    public static let translucentOpacityRange = 0.2...0.95
}

/// How the window comes in and goes out. The fade setting adds a fade to either.
public enum AnimationStyle: String, CaseIterable, Sendable {
    /// Appears in place, without moving.
    case appear
    /// Slides in from the slide edge.
    case slide
}

public enum SlideEdge: String, CaseIterable, Sendable {
    case top
    case bottom
}

/// Where the tab bar sits inside the window.
public enum TabBarPosition: String, CaseIterable, Sendable {
    case top
    case bottom
    /// Same side as the window slides from: top for the top edge, bottom for the bottom edge.
    case followSlideEdge

    public func edge(slidingFrom slideEdge: SlideEdge) -> SlideEdge {
        switch self {
        case .top: .top
        case .bottom: .bottom
        case .followSlideEdge: slideEdge
        }
    }
}

public enum DisplayMode: String, CaseIterable, Sendable {
    case main
    case active
    case specific
}

/// Where to show the window when the chosen display is gone.
public enum FallbackDisplay: String, CaseIterable, Sendable {
    case main
    case active
}

public enum NotifyResult: String, CaseIterable, Sendable {
    case always
    case failureOnly
}

/// UserDefaults keys. Shared by the AppKit side and the SwiftUI preferences (`@AppStorage`).
public enum SettingsKey {
    public static let showInDock = "showInDock"
    public static let scrollbackLines = "scrollbackLines"
    public static let slideEdge = "slideEdge"
    public static let tabBarPosition = "tabBarPosition"
    public static let animate = "animate"
    public static let animationStyle = "animationStyle"
    public static let animationDuration = "animationDuration"
    public static let fade = "fade"
    public static let copyOnSelect = "copyOnSelect"
    public static let displayMode = "displayMode"
    public static let specificDisplayID = "specificDisplayID"
    public static let fallbackDisplay = "fallbackDisplay"
    public static let heightRatio = "heightRatio"
    public static let notifyMinSeconds = "notifyMinSeconds"
    public static let notifyResult = "notifyResult"
    public static let confirmQuit = "confirmQuit"
    public static let confirmCloseLastTab = "confirmCloseLastTab"
    public static let translucent = "translucent"
    public static let translucentOpacity = "translucentOpacity"
    public static let lastPreferencesPane = "lastPreferencesPane"
    /// Empty means Ghostty's built-in font.
    public static let fontFamily = "fontFamily"
    public static let fontSize = "fontSize"
    public static let switchToASCII = "switchToASCII"
    public static let restoreInputSource = "restoreInputSource"
}

/// Typed view over UserDefaults. Missing values fall back to the defaults in `Constants`.
public struct AppSettings {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            SettingsKey.showInDock: true,
            SettingsKey.scrollbackLines: Constants.defaultScrollbackLines,
            SettingsKey.slideEdge: SlideEdge.top.rawValue,
            SettingsKey.tabBarPosition: TabBarPosition.top.rawValue,
            SettingsKey.animate: true,
            SettingsKey.animationStyle: AnimationStyle.slide.rawValue,
            SettingsKey.animationDuration: Constants.defaultAnimationDuration,
            SettingsKey.fade: false,
            SettingsKey.copyOnSelect: false,
            SettingsKey.displayMode: DisplayMode.active.rawValue,
            SettingsKey.heightRatio: Constants.defaultHeightRatio,
            SettingsKey.notifyMinSeconds: Constants.defaultNotifyMinSeconds,
            SettingsKey.notifyResult: NotifyResult.always.rawValue,
            SettingsKey.confirmQuit: true,
            SettingsKey.confirmCloseLastTab: true,
            SettingsKey.translucent: false,
            SettingsKey.translucentOpacity: Constants.defaultTranslucentOpacity,
            SettingsKey.fontFamily: "",
            SettingsKey.fontSize: Constants.defaultFontSize,
            SettingsKey.switchToASCII: true,
            SettingsKey.restoreInputSource: true,
        ])
    }

    public var showInDock: Bool { defaults.bool(forKey: SettingsKey.showInDock) }
    /// Off shows and hides the window at once: no slide and no fade.
    public var animate: Bool { defaults.bool(forKey: SettingsKey.animate) }
    /// Applies only while the animation is on.
    public var fade: Bool { animate && defaults.bool(forKey: SettingsKey.fade) }
    public var copyOnSelect: Bool { defaults.bool(forKey: SettingsKey.copyOnSelect) }
    /// Switch the input source to an ASCII one when the terminal takes the keyboard.
    public var switchToASCII: Bool { defaults.bool(forKey: SettingsKey.switchToASCII) }
    /// Put the previous input source back when leaving the terminal. Applies only while switching is on.
    public var restoreInputSource: Bool { switchToASCII && defaults.bool(forKey: SettingsKey.restoreInputSource) }

    public var confirmQuit: Bool {
        get { defaults.bool(forKey: SettingsKey.confirmQuit) }
        nonmutating set { defaults.set(newValue, forKey: SettingsKey.confirmQuit) }
    }

    public var confirmCloseLastTab: Bool {
        get { defaults.bool(forKey: SettingsKey.confirmCloseLastTab) }
        nonmutating set { defaults.set(newValue, forKey: SettingsKey.confirmCloseLastTab) }
    }

    public var translucent: Bool {
        get { defaults.bool(forKey: SettingsKey.translucent) }
        nonmutating set { defaults.set(newValue, forKey: SettingsKey.translucent) }
    }

    /// Opacity Ghostty draws the background with: the slider value while translucent, else opaque.
    public var backgroundOpacity: Double {
        translucent ? clamp(defaults.double(forKey: SettingsKey.translucentOpacity), Constants.translucentOpacityRange) : 1
    }

    public var fontFamily: String { defaults.string(forKey: SettingsKey.fontFamily) ?? "" }
    public var fontSize: Double { clamp(defaults.double(forKey: SettingsKey.fontSize), Constants.fontSizeRange) }

    public var scrollbackLines: Int {
        clamp(defaults.integer(forKey: SettingsKey.scrollbackLines), Constants.scrollbackLinesRange)
    }

    /// Seconds; 0 while the animation is off.
    public var animationDuration: Double {
        animate ? clamp(defaults.double(forKey: SettingsKey.animationDuration), Constants.animationDurationRange) : 0
    }

    public var notifyMinSeconds: Int {
        clamp(defaults.integer(forKey: SettingsKey.notifyMinSeconds), Constants.notifyMinSecondsRange)
    }

    public var heightRatio: Double {
        get { clamp(defaults.double(forKey: SettingsKey.heightRatio), Constants.heightRatioRange) }
        nonmutating set { defaults.set(clamp(newValue, Constants.heightRatioRange), forKey: SettingsKey.heightRatio) }
    }

    public var slideEdge: SlideEdge { value(SettingsKey.slideEdge) ?? .top }
    public var animationStyle: AnimationStyle { value(SettingsKey.animationStyle) ?? .slide }
    public var tabBarPosition: TabBarPosition { value(SettingsKey.tabBarPosition) ?? .top }
    /// The window side the tab bar is drawn on, after resolving "follow the slide edge".
    public var tabBarEdge: SlideEdge { tabBarPosition.edge(slidingFrom: slideEdge) }
    public var displayMode: DisplayMode { value(SettingsKey.displayMode) ?? .active }
    public var notifyResult: NotifyResult { value(SettingsKey.notifyResult) ?? .always }

    /// The preferences picker stores "" for "not selected"; that is the same as no value.
    public var specificDisplayID: String? {
        defaults.string(forKey: SettingsKey.specificDisplayID).flatMap { $0.isEmpty ? nil : $0 }
    }

    public var fallbackDisplay: FallbackDisplay? {
        get { value(SettingsKey.fallbackDisplay) }
        nonmutating set { defaults.set(newValue?.rawValue, forKey: SettingsKey.fallbackDisplay) }
    }

    private func value<T: RawRepresentable>(_ key: String) -> T? where T.RawValue == String {
        defaults.string(forKey: key).flatMap(T.init(rawValue:))
    }
}

func clamp<T: Comparable>(_ value: T, _ range: ClosedRange<T>) -> T {
    min(max(value, range.lowerBound), range.upperBound)
}
