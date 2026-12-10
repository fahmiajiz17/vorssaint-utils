// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct SoundOutputActivityCard: View {
    @Binding var value: Bool
    var reservesReason = false
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.soundOutputSwitcherEnabled) private var switcherEnabled = false

    static var isAvailable: Bool {
        AppFeature.soundOutputSwitcher.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.soundOutputSwitcherEnabled)
    }

    var body: some View {
        let installed = AppFeature.soundOutputSwitcher.isAvailable
        NotchEditorItem(symbol: "hifispeaker.2", title: FeatureStrings.outputSwitcher(l10n.language).islandActivity,
                        included: $value,
                        available: installed && switcherEnabled,
                        unavailableReason: installed
                            ? FeatureStrings.notchEditor(l10n.language).enableSetting(l10n.s.soundOutputSwitcherEnable)
                            : AppFeature.soundOutputSwitcher.enableReason(l10n),
                        unavailableAction: installed
                            ? { SettingsRouter.shared.request(AppFeature.soundOutputSwitcher.settingsDestination) }
                            : { AppFeature.soundOutputSwitcher.showInFeatures() },
                        reservesReason: reservesReason) {
            value.toggle()
        }
    }
}
