import CoreGraphics

/// Window frames for the slide animation, in screen coordinates (origin bottom-left).
public enum WindowGeometry {
    /// Frame when fully shown: full display width, `heightRatio` of the usable height,
    /// docked under the menu bar (top) or above the Dock (bottom). Full screen covers the whole
    /// display, menu bar and Dock included.
    public static func shownFrame(
        screen: CGRect, visible: CGRect, edge: SlideEdge, heightRatio: Double, fullScreen: Bool = false
    ) -> CGRect {
        if fullScreen { return screen }
        let height = (visible.height * clamp(heightRatio, Constants.heightRatioRange)).rounded()
        let y =
            switch edge {
            case .top: visible.maxY - height
            case .bottom: visible.minY
            }
        return CGRect(x: screen.minX, y: y, width: screen.width, height: height)
    }

    /// Where the content sits while hidden: for a slide, its full height past `edge` (up for the
    /// top edge, down for the bottom one), where the window clips it away; in place when it only appears.
    public static func hiddenOffset(height: CGFloat, edge: SlideEdge, style: AnimationStyle) -> CGFloat {
        switch (style, edge) {
        case (.appear, _): 0
        case (.slide, .top): height
        case (.slide, .bottom): -height
        }
    }

    /// Steps the grow (+1) and shrink (-1) keys apply for `edge`. Sliding from the bottom swaps them,
    /// so a key keeps moving the free edge the same way on screen whichever edge the window uses.
    public static func resizeSteps(_ steps: Int, edge: SlideEdge) -> Int {
        switch edge {
        case .top: steps
        case .bottom: -steps
        }
    }

    /// Height ratio after one press of the grow (+1) or shrink (-1) key.
    public static func resizedRatio(_ ratio: Double, steps: Int) -> Double {
        clamp(ratio + Double(steps) * Constants.resizeStep, Constants.heightRatioRange)
    }
}
