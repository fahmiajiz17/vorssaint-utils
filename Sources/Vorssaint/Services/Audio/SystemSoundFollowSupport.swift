// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum SystemSoundFollowSupport {
    /// The output that alerts and sound effects should move to after a shortcut switch, if any.
    static func target(enabled: Bool,
                       outputUID: String?,
                       systemSoundUID: String?,
                       systemSoundCapableUIDs: Set<String>) -> String? {
        guard enabled,
              let outputUID,
              outputUID != systemSoundUID,
              systemSoundCapableUIDs.contains(outputUID) else { return nil }
        return outputUID
    }
}
