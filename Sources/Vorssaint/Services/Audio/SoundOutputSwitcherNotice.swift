// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreAudio
import Foundation

extension SoundOutputSwitcher {
    /// Shows the output the shortcut landed on in the Dynamic Island.
    func announceCurrentOutput() {
        let mixer = AppVolumeMixer.shared
        guard let device = mixer.outputDevices.first(where: { $0.uid == mixer.currentOutputDeviceUID }) else { return }
        let text = FeatureStrings.outputSwitcher(L10n.shared.language)
        _ = NotchService.shared.show(NotchNotice(event: .soundOutput, title: text.islandTitle,
                                                 detail: device.name, symbol: Self.symbol(for: device)))
    }

    private static func symbol(for device: MixerOutputDevice) -> String {
        if device.isAirPlay { return "airplay.audio" }
        if device.isHeadphones { return NotchAccessorySupport.symbol(for: .audio, name: device.name) }
        switch device.priorityTier {
        case .builtIn: return PowerSampler.hasInternalBattery ? "laptopcomputer" : "desktopcomputer"
        case .virtual: return "waveform"
        case .hardware:
            return transportType(uid: device.uid).map(BrightnessSupport.isDisplayAudioTransport) == true
                ? "display" : "hifispeaker"
        }
    }

    private static func transportType(uid: String) -> UInt32? {
        var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyTranslateUIDToDevice,
                                                 mScope: kAudioObjectPropertyScopeGlobal,
                                                 mElement: kAudioObjectPropertyElementMain)
        var cfUID = uid as CFString
        var deviceID = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        let status = withUnsafeMutablePointer(to: &cfUID) { qualifier in
            AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address,
                                       UInt32(MemoryLayout<CFString>.size), qualifier, &size, &deviceID)
        }
        guard status == noErr, deviceID != kAudioObjectUnknown else { return nil }
        address.mSelector = kAudioDevicePropertyTransportType
        var transport: UInt32 = 0
        size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(deviceID, &address, 0, nil, &size, &transport) == noErr else { return nil }
        return transport
    }
}
