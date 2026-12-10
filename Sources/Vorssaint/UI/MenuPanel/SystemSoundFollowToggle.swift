// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct SystemSoundFollowToggle: View {
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.soundOutputSwitcherSystemSoundsFollow) private var enabled = true

    private var strings: OutputSwitcherStrings { FeatureStrings.outputSwitcher(l10n.language) }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Toggle(strings.systemSoundsTitle, isOn: $enabled)
                .toggleStyle(.checkbox)
                .font(.system(size: 11, weight: .medium))
            Text(strings.systemSoundsCaption)
                .font(.system(size: 9.5))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
