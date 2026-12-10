// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Combine

/// Switches the built-in panel off whenever an external display is in use.
final class BuiltInDisplayAutoOffService {
    static let shared = BuiltInDisplayAutoOffService()

    private typealias Support = BuiltInDisplayAutoOffSupport

    private var running = false
    private var state = Support.State()
    private var subscriptions = Set<AnyCancellable>()
    private var pending: DispatchWorkItem?
    private var unlockObserver: NSObjectProtocol?
    private var ownToggle: CGDirectDisplayID?
    private var turnedOnByPerson = false

    private init() {}

    func syncWithPreferences() {
        let wanted = AppFeature.brightness.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.builtInDisplayAutoOffEnabled)
        if wanted { start() } else { stop() }
    }

    private func start() {
        guard !running else {
            schedule()
            return
        }
        running = true
        state = Support.State()
        ownToggle = nil
        turnedOnByPerson = false
        let service = BrightnessService.shared
        service.$pendingDisplayIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] pending in self?.pendingChanged(pending) }
            .store(in: &subscriptions)
        service.$displays.map { _ in () }
            .merge(with: service.$drawableDisplays.map { _ in () })
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.schedule() }
            .store(in: &subscriptions)
        unlockObserver = DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            self?.schedule()
        }
        schedule()
    }

    private func stop() {
        guard running else { return }
        running = false
        subscriptions.removeAll()
        pending?.cancel()
        pending = nil
        if let unlockObserver { DistributedNotificationCenter.default().removeObserver(unlockObserver) }
        unlockObserver = nil
    }

    private func pendingChanged(_ pending: Set<CGDirectDisplayID>) {
        if let own = ownToggle, !pending.contains(own) { ownToggle = nil }
        let builtIn = BrightnessService.shared.displays.first(where: \.isBuiltIn)
        if let builtIn, pending.contains(builtIn.id), ownToggle != builtIn.id, !builtIn.isActive {
            turnedOnByPerson = true
        }
        schedule()
    }

    private func schedule() {
        pending?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.pending = nil
            self?.evaluate()
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Support.settleDelay, execute: work)
    }

    private func evaluate() {
        guard running else { return }
        let service = BrightnessService.shared
        let displays = service.displays
        let screens = displays.map {
            Support.Screen(id: $0.id, isBuiltIn: $0.isBuiltIn, isActive: $0.isActive,
                           isDrawable: service.drawableDisplays.contains($0.id),
                           isPending: service.isDisplayPending($0.id))
        }
        let builtIn = displays.first(where: \.isBuiltIn)
        let decision = Support.decide(
            enabled: true, screens: screens, screenLocked: Self.screenLocked(),
            canSwitchOff: builtIn.map(service.canToggleDisplay) ?? false,
            turnedOnByPerson: turnedOnByPerson && builtIn?.isActive == true, state: &state)
        if builtIn?.isActive == true { turnedOnByPerson = false }
        guard case let .switchOff(id) = decision,
              let display = displays.first(where: { $0.id == id && $0.isActive }) else { return }
        ownToggle = id
        service.toggleDisplay(display)
    }

    private static func screenLocked() -> Bool {
        guard let session = CGSessionCopyCurrentDictionary() as? [String: Any] else { return true }
        return KeepAwakeAutomationSupport.isScreenLocked(sessionDictionary: session)
    }
}
