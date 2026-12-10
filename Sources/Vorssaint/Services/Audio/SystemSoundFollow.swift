// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

extension AppVolumeMixer {
    /// Moves alerts and sound effects to the output the shortcut just selected.
    func followSystemSoundsToOutput() {
        let enabled = UserDefaults.standard.bool(forKey: DefaultsKey.soundOutputSwitcherSystemSoundsFollow)
        let capable = Set(outputDevices.filter(\.canBeDefaultSystemOutput).map(\.uid))
        guard let uid = SystemSoundFollowSupport.target(enabled: enabled,
                                                        outputUID: currentOutputDeviceUID,
                                                        systemSoundUID: currentSystemSoundOutputDeviceUID,
                                                        systemSoundCapableUIDs: capable) else { return }
        setSystemSoundOutputDeviceUID(uid)
    }
}
