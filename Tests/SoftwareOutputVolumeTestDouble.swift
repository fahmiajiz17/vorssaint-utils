// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation
import CoreAudio

struct SoftwareOutput: Equatable {
    let deviceID: AudioObjectID
    let deviceUID: String
    let deviceName: String
    var volume: Double
    var muted: Bool
}

/// Inert stand-in for the software output volume in contracts that compile mixer and key-tap bodies.
final class SoftwareOutputVolume {
    static let shared = SoftwareOutputVolume()

    var output: SoftwareOutput?
    var wantsVolumeKeys: Bool { false }

    func requestAdjustment(volume: Double?, muted: Bool?) -> Bool { false }
    func requestStep(_ level: (Double) -> Double) -> Bool { false }
    func requestMuteToggle() -> Bool { false }
    func noteOutputControls(deviceID: AudioObjectID?, uid: String?, hasHardwareVolume: Bool) {}
    func monitorSpeakersChanged() {}
    func routeVolumeKey<Event, Flags>(_ nsEvent: Event, flags: Flags) -> Bool { false }
}
