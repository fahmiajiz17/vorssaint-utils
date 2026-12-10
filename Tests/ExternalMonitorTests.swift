// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum ExternalMonitorTests {
    static func run(_ suite: TestSuite) {
        gainCurve(suite)
        engineNeed(suite)
        outputOwnership(suite)
        adjustments(suite)
        keySteps(suite)
        storedState(suite)
        renderWatch(suite)
        rebuildBudget(suite)
        autoOffSwitchesOff(suite)
        autoOffRespectsPerson(suite)
        autoOffSafety(suite)
        strings(suite)
        systemSoundFollow(suite)
        overlayPlacement(suite)
    }

    private typealias Volume = SoftwareOutputVolumeSupport
    private typealias AutoOff = BuiltInDisplayAutoOffSupport

    private static func gainCurve(_ suite: TestSuite) {
        suite.expect(Volume.gain(level: 1, muted: false) == 1, "full volume leaves the sound untouched")
        suite.expect(Volume.gain(level: 0, muted: false) == 0, "zero volume is silence")
        suite.expect(Volume.gain(level: 0.8, muted: true) == 0, "mute silences whatever the level")
        suite.expect(abs(Volume.gain(level: 0.5, muted: false) - 0.25) < 0.0001,
                     "half way is a quarter of the amplitude, about -12 dB")
        suite.expect(Volume.gain(level: 3, muted: false) == 1 && Volume.gain(level: -1, muted: false) == 0,
                     "levels outside 0...1 are clamped")
        suite.expect(Volume.gain(level: .nan, muted: false) == 1, "an unreadable level falls back to untouched sound")
        let levels = stride(from: 0.0, through: 1.0, by: 1.0 / 16).map { Volume.gain(level: $0, muted: false) }
        suite.expect(zip(levels, levels.dropFirst()).allSatisfy { $0 < $1 }, "every key step is louder than the last")
    }

    private static func engineNeed(_ suite: TestSuite) {
        suite.expect(!Volume.needsEngine(level: 1, muted: false), "nothing is tapped at 100%")
        suite.expect(Volume.needsEngine(level: 0.99, muted: false), "anything below 100% needs the engine")
        suite.expect(Volume.needsEngine(level: 1, muted: true), "mute at 100% still needs the engine")
    }

    private static func candidate(hardware: Bool = false, airPlay: Bool = false, uid: String = "hdmi")
        -> Volume.Candidate {
        Volume.Candidate(deviceID: 86, uid: uid, name: "ASUS VG249", hasHardwareVolume: hardware, isAirPlay: airPlay)
    }

    private static func outputOwnership(_ suite: TestSuite) {
        func takes(enabled: Bool = true, mixer: Bool = true, taps: Bool = true,
                   _ candidate: Volume.Candidate?, monitor: Bool = false, conflict: Bool = false) -> Bool {
            Volume.takesOutput(enabled: enabled, mixerAvailable: mixer, tapsSupported: taps,
                               candidate: candidate, monitorSpeakersOwnOutput: monitor,
                               conflictingAppRunning: conflict)
        }
        suite.expect(takes(candidate()), "an HDMI output without volume control is taken")
        suite.expect(!takes(candidate(hardware: true)), "an output macOS can turn down is left to macOS")
        suite.expect(!takes(candidate(airPlay: true)), "AirPlay keeps its own volume")
        suite.expect(!takes(candidate(), monitor: true), "a monitor's own speakers over DDC win over the software volume")
        suite.expect(!takes(enabled: false, candidate()), "the option turned off leaves every output alone")
        suite.expect(!takes(mixer: false, candidate()), "the volume mixer feature has to be on")
        suite.expect(!takes(taps: false, candidate()), "systems without process taps never take an output")
        suite.expect(!takes(nil) && !takes(candidate(uid: "")), "no device or a device without an identity is never taken")
        suite.expect(!takes(candidate(), conflict: true),
                     "another app that processes all system sound pauses the software volume")
        suite.expect(Volume.conflicts(bundleID: "com.boldbiscuit.eqbase") && Volume.conflicts(bundleID: "com.bitgapp.eqMac")
                        && !Volume.conflicts(bundleID: "com.apple.Music") && !Volume.conflicts(bundleID: nil),
                     "EQBase and similar processors are recognised regardless of case, other apps are not")
    }

    private static func adjustments(_ suite: TestSuite) {
        let current = Volume.Change(volume: 0.4, muted: true)
        suite.expect(Volume.adjusted(volume: 0.7, muted: nil, from: current) == .init(volume: 0.7, muted: false),
                     "moving the slider brings a muted output back")
        suite.expect(Volume.adjusted(volume: nil, muted: false, from: current) == .init(volume: 0.4, muted: false),
                     "unmuting keeps the stored level")
        suite.expect(Volume.adjusted(volume: nil, muted: nil, from: current) == current, "an empty request changes nothing")
        suite.expect(Volume.adjusted(volume: 4, muted: nil, from: current).volume == 1, "a typed level above 100% is clamped")
    }

    private static func keySteps(_ suite: TestSuite) {
        let up: (Double) -> Double = { min(1, $0 + 1.0 / 16) }
        let down: (Double) -> Double = { max(0, $0 - 1.0 / 16) }
        suite.expect(Volume.stepped(up, from: .init(volume: 0.5, muted: false)) == .init(volume: 0.5625, muted: false),
                     "volume up adds one step")
        suite.expect(Volume.stepped(up, from: .init(volume: 0.5, muted: true)) == .init(volume: 0.0625, muted: false),
                     "volume up while muted starts from silence, as macOS does")
        suite.expect(Volume.stepped(down, from: .init(volume: 0.5, muted: true)) == .init(volume: 0.5, muted: true),
                     "volume down while muted keeps it muted and the level stored")
        suite.expect(Volume.stepped({ _ in .infinity }, from: .init(volume: 0.5, muted: false)) == nil,
                     "a step that is not a number is refused")
    }

    private static func storedState(_ suite: TestSuite) {
        let levels = Volume.storedLevels(["a": 0.5, "b": 3, "c": "loud", "": 0.2, "d": Double.nan])
        suite.expect(levels == ["a": 0.5, "b": 1], "stored levels are sanitized and junk is dropped")
        suite.expect(Volume.storedLevels("nope").isEmpty, "a stored value of the wrong type reads as nothing")
        suite.expect(Volume.storedMutes(["a", 3, "", "b"]) == ["a", "b"], "stored mutes keep only real device identities")
    }

    private static func renderWatch(_ suite: TestSuite) {
        var watch = Volume.RenderWatch()
        suite.expect(watch.observe(cycles: 10) == .waiting, "the first reading has nothing to compare with")
        suite.expect(watch.observe(cycles: 50) == .rendering, "advancing cycles mean the engine renders")
        suite.expect(watch.observe(cycles: 50) == .waiting, "one quiet check is not yet a stall")
        suite.expect(watch.observe(cycles: 50) == .stalled, "two quiet checks in a row are a stall")
        watch.reset()
        suite.expect(watch.observe(cycles: 50) == .waiting, "a reset starts counting again")
    }

    private static func rebuildBudget(_ suite: TestSuite) {
        var budget = Volume.RebuildBudget()
        let early = (0..<3).map { budget.allows(at: Double($0)) }
        suite.expect(early == [true, true, true] && !budget.allows(at: 4),
                     "three rebuilds inside the window, then the output is left alone")
        suite.expect(budget.allows(at: 40), "the budget refills once the window has passed")
    }

    private static func screen(_ id: UInt32, builtIn: Bool = false, active: Bool = true,
                               drawable: Bool = true, pending: Bool = false) -> AutoOff.Screen {
        AutoOff.Screen(id: id, isBuiltIn: builtIn, isActive: active, isDrawable: drawable, isPending: pending)
    }

    private static func decide(_ screens: [AutoOff.Screen], state: inout AutoOff.State, enabled: Bool = true,
                               locked: Bool = false, canSwitchOff: Bool = true,
                               person: Bool = false) -> AutoOff.Decision {
        AutoOff.decide(enabled: enabled, screens: screens, screenLocked: locked, canSwitchOff: canSwitchOff,
                       turnedOnByPerson: person, state: &state)
    }

    private static func autoOffSwitchesOff(_ suite: TestSuite) {
        var state = AutoOff.State()
        let both = [screen(1, builtIn: true), screen(2)]
        suite.expect(decide(both, state: &state) == .switchOff(1), "an active external display switches the built-in off")
        suite.expect(decide([screen(1, builtIn: true, active: false), screen(2)], state: &state) == .none,
                     "nothing more to do once the built-in is off")
        suite.expect(decide(both, state: &state) == .switchOff(1),
                     "macOS bringing the panel back after a wake is undone again")
        var alone = AutoOff.State()
        suite.expect(decide([screen(1, builtIn: true)], state: &alone) == .none, "without an external display the panel stays")
        suite.expect(decide([screen(1, builtIn: true), screen(2, drawable: false)], state: &alone) == .none,
                     "a virtual or blank external display does not count")
        suite.expect(decide([screen(2)], state: &alone) == .none, "a Mac without a built-in panel has nothing to switch")
    }

    private static func autoOffRespectsPerson(_ suite: TestSuite) {
        var state = AutoOff.State()
        let both = [screen(1, builtIn: true), screen(2)]
        _ = decide(both, state: &state)
        suite.expect(decide(both, state: &state, person: true) == .none, "turning the panel on by hand is respected")
        suite.expect(decide(both, state: &state) == .none, "and it stays on while the same displays remain")
        suite.expect(decide([screen(1, builtIn: true), screen(3)], state: &state) == .switchOff(1),
                     "a different external display starts over")
    }

    private static func autoOffSafety(_ suite: TestSuite) {
        let both = [screen(1, builtIn: true), screen(2)]
        var state = AutoOff.State()
        suite.expect(decide(both, state: &state, enabled: false) == .none, "the option off changes nothing")
        suite.expect(decide(both, state: &state, locked: true) == .none, "the lock screen keeps the panel up")
        suite.expect(decide(both, state: &state, canSwitchOff: false) == .none,
                     "the last usable display is never switched off")
        suite.expect(decide([screen(1, builtIn: true, pending: true), screen(2)], state: &state) == .none,
                     "a display already being switched is left alone")
        var failing = AutoOff.State()
        let attempts = (0..<5).map { _ in decide(both, state: &failing) }
        suite.expect(attempts.filter { $0 != .none }.count == AutoOff.attemptLimit,
                     "a panel that refuses to switch off is tried a limited number of times")
    }

    private static func strings(_ suite: TestSuite) {
        for language in AppLanguage.allCases {
            let strings = FeatureStrings.externalMonitor(language)
            let all = [strings.softwareVolumeTitle, strings.softwareVolumeCaption, strings.softwareVolumeKeys,
                       strings.softwareVolumeActiveFormat, strings.softwareVolumePermission,
                       strings.softwareVolumeUnavailable, strings.softwareVolumeKeysNeedAccess,
                       strings.softwareVolumeHelp, strings.softwareVolumePausedFormat,
                       strings.autoOffTitle, strings.autoOffCaption]
            suite.expect(all.allSatisfy { !$0.isEmpty }, "every external monitor string is translated (\(language.rawValue))")
            suite.expect(strings.softwareVolumeActive("ASUS").contains("ASUS"),
                         "the active output names the device (\(language.rawValue))")
            suite.expect(strings.softwareVolumePausedFormat.components(separatedBy: "%@").count == 3
                            && strings.softwareVolumePaused("EQBase").contains("EQBase"),
                         "the pause notice names the other app twice (\(language.rawValue))")
        }
    }

    private static func systemSoundFollow(_ suite: TestSuite) {
        let capable: Set<String> = ["speakers", "monitor"]
        func target(_ enabled: Bool = true, output: String?, system: String?) -> String? {
            SystemSoundFollowSupport.target(enabled: enabled, outputUID: output, systemSoundUID: system,
                                            systemSoundCapableUIDs: capable)
        }
        suite.expect(target(output: "monitor", system: "speakers") == "monitor",
                     "system sounds move to the output the shortcut selected")
        suite.expect(target(false, output: "monitor", system: "speakers") == nil,
                     "system sounds stay put when following is off")
        suite.expect(target(output: "monitor", system: "monitor") == nil,
                     "system sounds already on the new output are left alone")
        suite.expect(target(output: "airplay", system: "speakers") == nil,
                     "an output that cannot play system sounds keeps the current one")
        suite.expect(target(output: nil, system: "speakers") == nil,
                     "an unknown output changes nothing")
        for language in AppLanguage.allCases {
            let strings = FeatureStrings.outputSwitcher(language)
            suite.expect([strings.systemSoundsTitle, strings.systemSoundsCaption,
                          strings.islandActivity, strings.islandTitle].allSatisfy { !$0.isEmpty },
                         "the output switcher options are translated (\(language.rawValue))")
        }
    }

    private static func overlayPlacement(_ suite: TestSuite) {
        let size = CGSize(width: 196, height: 154)
        let screen = CGRect(x: 0, y: 70, width: 1920, height: 1010)
        let frame = BrightnessOSDPlacement.frame(size: size, visibleFrame: screen)
        suite.expect(frame.midX == screen.midX, "the overlay stays centered across the screen")
        suite.expect(frame.minY > screen.minY && frame.maxY < screen.midY,
                     "the overlay rests low on the screen, above the Dock")
        let secondary = CGRect(x: 1920, y: -200, width: 2560, height: 1415)
        let placed = BrightnessOSDPlacement.frame(size: size, visibleFrame: secondary)
        suite.expect(secondary.contains(placed) && placed.midX == secondary.midX,
                     "the overlay lands on its own display wherever that display sits")
        let tiny = CGRect(x: 0, y: 0, width: 300, height: 180)
        suite.expect(tiny.contains(BrightnessOSDPlacement.frame(size: size, visibleFrame: tiny)),
                     "a short screen still shows the whole overlay")
    }
}
