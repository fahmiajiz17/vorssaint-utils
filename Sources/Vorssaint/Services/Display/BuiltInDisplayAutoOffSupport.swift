// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Pure decisions for switching the built-in panel off while an external display is in use.
enum BuiltInDisplayAutoOffSupport {
    static let settleDelay: TimeInterval = 1.5
    static let attemptLimit = 3

    struct Screen: Equatable {
        let id: UInt32
        let isBuiltIn: Bool
        let isActive: Bool
        let isDrawable: Bool
        let isPending: Bool
    }

    struct State: Equatable {
        fileprivate(set) var externals: Set<UInt32> = []
        fileprivate(set) var attempts = 0
        fileprivate(set) var keptOnFor: Set<UInt32>?
    }

    enum Decision: Equatable {
        case none
        case switchOff(UInt32)
    }

    static func decide(enabled: Bool, screens: [Screen], screenLocked: Bool, canSwitchOff: Bool,
                       turnedOnByPerson: Bool, state: inout State) -> Decision {
        let externals = Set(screens.filter { !$0.isBuiltIn && $0.isActive && $0.isDrawable }.map(\.id))
        if externals != state.externals {
            state.externals = externals
            state.attempts = 0
            state.keptOnFor = nil
        }
        guard let builtIn = screens.first(where: \.isBuiltIn) else { return .none }
        guard builtIn.isActive else {
            state.attempts = 0
            return .none
        }
        guard enabled, !externals.isEmpty else { return .none }
        if turnedOnByPerson {
            state.keptOnFor = externals
            return .none
        }
        guard state.keptOnFor != externals, state.attempts < attemptLimit,
              !builtIn.isPending, !screenLocked, canSwitchOff else { return .none }
        state.attempts += 1
        return .switchOff(builtIn.id)
    }
}
