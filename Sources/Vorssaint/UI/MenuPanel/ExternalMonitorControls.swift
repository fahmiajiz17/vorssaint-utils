// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct SoftwareVolumeOptionControls: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = SoftwareOutputVolume.shared
    @ObservedObject private var permissions = Permissions.shared
    @AppStorage(DefaultsKey.softwareVolumeEnabled) private var enabled = true
    @AppStorage(DefaultsKey.softwareVolumeKeysEnabled) private var keysEnabled = true

    private var strings: ExternalMonitorStrings { FeatureStrings.externalMonitor(l10n.language) }

    var body: some View {
        if AppVolumeMixer.isSupported {
            VStack(alignment: .leading, spacing: 3) {
                Toggle(strings.softwareVolumeTitle, isOn: $enabled)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 11.5, weight: .medium))
                    .onChange(of: enabled) { _, _ in service.syncWithPreferences() }

                Text(strings.softwareVolumeCaption)
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if enabled {
                    Toggle(strings.softwareVolumeKeys, isOn: $keysEnabled)
                        .toggleStyle(.checkbox)
                        .font(.system(size: 10.5, weight: .medium))
                        .onChange(of: keysEnabled) { _, isOn in
                            if isOn { permissions.requestAccessibility() }
                            service.syncWithPreferences()
                        }
                    status
                }
            }
        }
    }

    @ViewBuilder
    private var status: some View {
        if let app = service.conflictingAppName {
            message(strings.softwareVolumePaused(app), systemImage: "pause.circle")
        }
        if let output = service.output {
            message(strings.softwareVolumeActive(output.deviceName), systemImage: "speaker.wave.2")
        }
        if service.needsPermission {
            message(strings.softwareVolumePermission, systemImage: "exclamationmark.triangle")
            Button(l10n.s.permissionOpenSettings) { permissions.openAudioCaptureSettings() }
                .buttonStyle(.link)
                .font(.system(size: 10.5, weight: .medium))
        } else if service.engineUnavailable {
            message(strings.softwareVolumeUnavailable, systemImage: "exclamationmark.triangle")
        }
        if keysEnabled, service.output != nil, !permissions.accessibility {
            message(strings.softwareVolumeKeysNeedAccess, systemImage: "hand.raised")
            Button(l10n.s.permissionOpenSettings) { permissions.openAccessibilitySettings() }
                .buttonStyle(.link)
                .font(.system(size: 10.5, weight: .medium))
        }
    }

    private func message(_ text: String, systemImage: String) -> some View {
        Label(text, systemImage: systemImage)
            .font(.system(size: 9.5))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// The software volume shown under the monitor whose speakers carry the sound.
struct SoftwareMonitorVolumeRow: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = SoftwareOutputVolume.shared
    @ObservedObject private var brightness = BrightnessService.shared
    let display: BrightnessDisplay
    let compact: Bool

    private var strings: ExternalMonitorStrings { FeatureStrings.externalMonitor(l10n.language) }

    var body: some View {
        if display.isActive, display.audio == nil, let output = service.output, carries(output) {
            HStack(spacing: compact ? 6 : 12) {
                Button {
                    service.requestMuteToggle()
                } label: {
                    Image(systemName: output.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.system(size: compact ? 10 : 12, weight: .semibold))
                        .foregroundStyle(output.muted ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                        .frame(width: 16)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(output.deviceName)
                Slider(value: Binding(get: { output.volume },
                                      set: { service.requestAdjustment(volume: $0, muted: nil) }), in: 0...1)
                    .controlSize(compact ? .small : .regular)
                    .accessibilityLabel(output.deviceName)
                Text("\(Int((output.volume * 100).rounded()))%")
                    .font(compact ? .system(size: 10, weight: .semibold).monospacedDigit() : .body.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .fixedSize()
                    .frame(minWidth: compact ? 30 : 52, alignment: .trailing)
            }
            .help(strings.softwareVolumeHelp)
        }
    }

    private func carries(_ output: SoftwareOutput) -> Bool {
        BrightnessSupport.displayForAudioOutput(
            deviceName: output.deviceName,
            candidates: brightness.displays.map { (id: $0.id, name: $0.name) }) == display.id
    }
}

struct BuiltInDisplayAutoOffToggle: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var brightness = BrightnessService.shared
    @AppStorage(DefaultsKey.builtInDisplayAutoOffEnabled) private var enabled = false
    var settingsMode = false

    private var strings: ExternalMonitorStrings { FeatureStrings.externalMonitor(l10n.language) }

    var body: some View {
        if brightness.displays.contains(where: \.isBuiltIn) {
            if settingsMode {
                SettingsRow(symbol: "laptopcomputer.slash", title: strings.autoOffTitle, caption: strings.autoOffCaption) {
                    toggle.labelsHidden()
                }
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    toggle
                    Text(strings.autoOffCaption)
                        .font(.system(size: 9.5))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var toggle: some View {
        Toggle(strings.autoOffTitle, isOn: $enabled)
            .onChange(of: enabled) { _, _ in BuiltInDisplayAutoOffService.shared.syncWithPreferences() }
    }
}
