// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Pure decisions for the software volume of outputs macOS cannot turn down.
enum SoftwareOutputVolumeSupport {
    static let unityThreshold = 0.9995
    static let unityTeardownDelay: TimeInterval = 3
    static let renderCheckInterval: TimeInterval = 2
    static let rebuildLimit = 3
    static let rebuildWindow: TimeInterval = 30
    static let conflictingBundleIDs: Set<String> = [
        "com.boldbiscuit.eqbase", "com.bitgapp.eqmac", "com.globaldelight.boom3d", "com.rogueamoeba.soundsource",
    ]

    static func conflicts(bundleID: String?) -> Bool {
        guard let bundleID else { return false }
        return conflictingBundleIDs.contains(bundleID.lowercased())
    }

    static func sanitizedLevel(_ level: Double) -> Double {
        guard level.isFinite else { return 1 }
        return min(max(level, 0), 1)
    }

    /// Perceptual gain for a 0...1 level.
    static func gain(level: Double, muted: Bool) -> Float {
        guard !muted else { return 0 }
        let value = sanitizedLevel(level)
        return Float(value * value)
    }

    static func needsEngine(level: Double, muted: Bool) -> Bool {
        muted || sanitizedLevel(level) < unityThreshold
    }

    struct Candidate: Equatable {
        let deviceID: UInt32
        let uid: String
        let name: String
        let hasHardwareVolume: Bool
        let isAirPlay: Bool
    }

    static func takesOutput(enabled: Bool, mixerAvailable: Bool, tapsSupported: Bool,
                            candidate: Candidate?, monitorSpeakersOwnOutput: Bool,
                            conflictingAppRunning: Bool) -> Bool {
        guard enabled, mixerAvailable, tapsSupported, let candidate, !candidate.uid.isEmpty,
              !monitorSpeakersOwnOutput, !conflictingAppRunning else { return false }
        return !candidate.hasHardwareVolume && !candidate.isAirPlay
    }

    struct Change: Equatable {
        let volume: Double
        let muted: Bool
    }

    static func adjusted(volume: Double?, muted: Bool?, from current: Change) -> Change {
        let level = volume.map(sanitizedLevel) ?? current.volume
        let nextMuted = muted ?? (volume == nil ? current.muted : false)
        return Change(volume: level, muted: nextMuted)
    }

    static func stepped(_ level: (Double) -> Double, from current: Change) -> Change? {
        let start = current.muted ? 0 : current.volume
        let target = level(start)
        guard target.isFinite else { return nil }
        let clamped = sanitizedLevel(target)
        if current.muted, clamped <= 0 { return current }
        return Change(volume: clamped, muted: false)
    }

    static func storedLevels(_ raw: Any?) -> [String: Double] {
        guard let dictionary = raw as? [String: Any] else { return [:] }
        var levels: [String: Double] = [:]
        for (uid, value) in dictionary where !uid.isEmpty {
            guard let number = value as? NSNumber else { continue }
            let level = number.doubleValue
            guard level.isFinite else { continue }
            levels[uid] = sanitizedLevel(level)
        }
        return levels
    }

    static func storedMutes(_ raw: Any?) -> Set<String> {
        guard let list = raw as? [Any] else { return [] }
        return Set(list.compactMap { $0 as? String }.filter { !$0.isEmpty })
    }

    /// Detects an IO callback the HAL stopped driving.
    struct RenderWatch: Equatable {
        private var lastCycles: UInt64?
        private var idleChecks = 0

        enum Verdict: Equatable { case rendering, waiting, stalled }

        mutating func observe(cycles: UInt64) -> Verdict {
            defer { lastCycles = cycles }
            guard let lastCycles else { return .waiting }
            if cycles != lastCycles {
                idleChecks = 0
                return .rendering
            }
            idleChecks += 1
            return idleChecks >= 2 ? .stalled : .waiting
        }

        mutating func reset() {
            lastCycles = nil
            idleChecks = 0
        }
    }

    /// Limits engine rebuilds within a time window.
    struct RebuildBudget: Equatable {
        private var attempts: [TimeInterval] = []

        mutating func allows(at now: TimeInterval, limit: Int = SoftwareOutputVolumeSupport.rebuildLimit,
                             window: TimeInterval = SoftwareOutputVolumeSupport.rebuildWindow) -> Bool {
            attempts = attempts.filter { now - $0 < window }
            guard attempts.count < limit else { return false }
            attempts.append(now)
            return true
        }

        mutating func reset() { attempts.removeAll() }
    }
}
