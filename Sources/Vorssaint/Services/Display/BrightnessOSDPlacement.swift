// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreGraphics

enum BrightnessOSDPlacement {
    static let bottomShare: CGFloat = 0.12
    static let minimumBottomGap: CGFloat = 40

    /// Centered horizontally and resting low on the screen, above the Dock, like the classic macOS overlay.
    static func frame(size: CGSize, visibleFrame: CGRect) -> CGRect {
        let gap = max(minimumBottomGap, visibleFrame.height * bottomShare)
        let y = min(visibleFrame.minY + gap, visibleFrame.maxY - size.height)
        return CGRect(x: visibleFrame.midX - size.width / 2, y: max(visibleFrame.minY, y),
                      width: size.width, height: size.height)
    }
}
