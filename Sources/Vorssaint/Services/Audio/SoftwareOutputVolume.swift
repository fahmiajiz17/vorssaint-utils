// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import AudioToolbox
import Combine
import CoreAudio
import CoreAudioTapCompat

struct SoftwareOutput: Equatable {
    let deviceID: AudioObjectID
    let deviceUID: String
    let deviceName: String
    var volume: Double
    var muted: Bool
}

/// Per-device gain shared by every render path that plays into that device.
enum SoftwareOutputGain {
    private static let lock = NSLock()
    private static var boxes: [String: AtomicFloatBox] = [:]

    static func box(forDeviceUID uid: String) -> AtomicFloatBox {
        lock.withLock {
            if let box = boxes[uid] { return box }
            let box = AtomicFloatBox(1)
            boxes[uid] = box
            return box
        }
    }

    static func apply(_ gain: Float, toDeviceUID uid: String?) {
        if let uid { box(forDeviceUID: uid).value = gain }
        let others = lock.withLock { boxes.filter { $0.key != uid }.map(\.value) }
        for box in others { box.value = 1 }
    }
}

/// Volume and mute for outputs whose level macOS cannot set, such as a monitor on HDMI.
final class SoftwareOutputVolume: ObservableObject {
    static let shared = SoftwareOutputVolume()

    @Published private(set) var output: SoftwareOutput?
    @Published private(set) var needsPermission = false
    @Published private(set) var engineUnavailable = false
    @Published private(set) var conflictingAppName: String?

    private typealias Support = SoftwareOutputVolumeSupport

    private var running = false
    private var candidate: Support.Candidate?
    private var verifiedUID: String?
    private var verificationGeneration = 0
    private var levels: [String: Double] = [:]
    private var mutes: Set<String> = []
    private var persistWork: DispatchWorkItem?

    private var engine: SoftwareVolumeRendering?
    private var buildToken = 0
    private var buildInFlight = false
    private var buildAgain = false
    private var mixerTappedObjects: Set<AudioObjectID> = []
    private var unityTeardown: DispatchWorkItem?
    private var renderTimer: Timer?
    private var renderWatch = Support.RenderWatch()
    private var rebuildBudget = Support.RebuildBudget()
    private var subscriptions = Set<AnyCancellable>()
    private var wakeObserver: NSObjectProtocol?
    private let engineQueue = DispatchQueue(label: "com.vorssaint.utils.software-volume", qos: .userInitiated)

    private var heldKeys: Set<BrightnessSupport.VolumeKeyAction> = []
    private var clickOnRelease = false
    private static let clickSound = NSSound(
        contentsOfFile: "/System/Library/LoginPlugins/BezelServices.loginPlugin/Contents/Resources/volume.aiff",
        byReference: true)

    private init() {}

    var isEnabled: Bool {
        AppFeature.mixer.isAvailable && AppVolumeMixer.isSupported
            && UserDefaults.standard.bool(forKey: DefaultsKey.softwareVolumeEnabled)
    }

    var wantsVolumeKeys: Bool {
        running && output != nil && UserDefaults.standard.bool(forKey: DefaultsKey.softwareVolumeKeysEnabled)
    }


    func syncWithPreferences() {
        if isEnabled { start() } else { stop() }
        PreciseVolumeRollerService.shared.syncWithPreferences()
    }

    private func start() {
        guard !running else {
            evaluate()
            return
        }
        running = true
        levels = Support.storedLevels(UserDefaults.standard.dictionary(forKey: DefaultsKey.softwareVolumeLevels))
        mutes = Support.storedMutes(UserDefaults.standard.array(forKey: DefaultsKey.softwareVolumeMutedOutputs))
        AppVolumeMixer.shared.tappedProcessObjectsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] objects in self?.mixerTapsChanged(objects) }
            .store(in: &subscriptions)
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.renderWatch.reset()
            self.rebuildBudget.reset()
            self.reconcileEngine()
        }
        conflictingAppName = Self.conflictingAppName(in: NSWorkspace.shared.runningApplications)
        NSWorkspace.shared.publisher(for: \.runningApplications, options: [.new])
            .map(Self.conflictingAppName(in:))
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] name in
                guard let self, self.running else { return }
                self.conflictingAppName = name
                self.evaluate()
            }
            .store(in: &subscriptions)
        AppVolumeMixer.shared.announceOutputControls()
        evaluate()
    }

    private static func conflictingAppName(in apps: [NSRunningApplication]) -> String? {
        apps.first { !$0.isTerminated && Support.conflicts(bundleID: $0.bundleIdentifier) }
            .map { $0.localizedName ?? $0.bundleIdentifier ?? "" }
    }

    func stop() {
        guard running else { return }
        running = false
        subscriptions.removeAll()
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        wakeObserver = nil
        conflictingAppName = nil
        flushPersistence()
        release()
        candidate = nil
        mixerTappedObjects = []
        heldKeys.removeAll()
        needsPermission = false
        engineUnavailable = false
    }


    /// Called by the mixer whenever it reads the default output's controls.
    func noteOutputControls(deviceID: AudioObjectID?, uid: String?, hasHardwareVolume: Bool) {
        guard running else { return }
        let device = AppVolumeMixer.shared.outputDevices.first { $0.uid == uid }
        let next = deviceID.flatMap { id in uid.map {
            Support.Candidate(deviceID: id, uid: $0, name: device?.name ?? "",
                              hasHardwareVolume: hasHardwareVolume, isAirPlay: device?.isAirPlay ?? false)
        } }
        guard next != candidate else { return }
        candidate = next
        evaluate()
    }

    /// Called by the mixer when a monitor's own speakers take or release the output.
    func monitorSpeakersChanged() {
        guard running else { return }
        evaluate()
    }

    private func evaluate() {
        let takes = Support.takesOutput(enabled: running, mixerAvailable: AppFeature.mixer.isAvailable,
                                        tapsSupported: AppVolumeMixer.isSupported, candidate: candidate,
                                        monitorSpeakersOwnOutput: AppVolumeMixer.shared.outputIsMonitorSpeakers,
                                        conflictingAppRunning: conflictingAppName != nil)
        guard takes, let candidate else {
            release()
            return
        }
        if verifiedUID == candidate.uid, output?.deviceUID == candidate.uid {
            reconcileEngine()
            return
        }
        verificationGeneration &+= 1
        let generation = verificationGeneration
        engineQueue.async { [weak self] in
            let settable = AppVolumeMixer.hasSettableOutputVolume(for: candidate.deviceID)
            let alive = AppVolumeMixer.isOutputDeviceAlive(candidate.deviceID)
            DispatchQueue.main.async {
                guard let self, self.running, generation == self.verificationGeneration,
                      self.candidate == candidate else { return }
                guard !settable, alive else {
                    self.release()
                    return
                }
                self.take(candidate)
            }
        }
    }

    private func take(_ candidate: Support.Candidate) {
        if output?.deviceUID != candidate.uid { tearDownEngine() }
        verifiedUID = candidate.uid
        let level = levels[candidate.uid] ?? 1
        output = SoftwareOutput(deviceID: candidate.deviceID, deviceUID: candidate.uid,
                                deviceName: candidate.name, volume: level,
                                muted: mutes.contains(candidate.uid))
        applyGain()
        reconcileEngine()
        AppVolumeMixer.shared.republishSoftwareOutput()
        PreciseVolumeRollerService.shared.syncWithPreferences()
    }

    private func release() {
        verificationGeneration &+= 1
        verifiedUID = nil
        tearDownEngine()
        SoftwareOutputGain.apply(1, toDeviceUID: nil)
        guard output != nil else { return }
        output = nil
        heldKeys.removeAll()
        AppVolumeMixer.shared.republishSoftwareOutput()
        PreciseVolumeRollerService.shared.syncWithPreferences()
    }


    @discardableResult
    func requestAdjustment(volume: Double?, muted: Bool?) -> Bool {
        guard let output, volume?.isFinite != false else { return false }
        commit(Support.adjusted(volume: volume, muted: muted,
                                from: .init(volume: output.volume, muted: output.muted)))
        return true
    }

    @discardableResult
    func requestStep(_ level: (Double) -> Double) -> Bool {
        guard let output,
              let change = Support.stepped(level, from: .init(volume: output.volume, muted: output.muted))
        else { return false }
        commit(change)
        return true
    }

    @discardableResult
    func requestMuteToggle() -> Bool {
        guard let output else { return false }
        commit(.init(volume: output.volume, muted: !output.muted))
        return true
    }

    private func commit(_ change: Support.Change) {
        guard var next = output else { return }
        next.volume = change.volume
        next.muted = change.muted
        guard next != output else { return }
        output = next
        levels[next.deviceUID] = next.volume
        if next.muted { mutes.insert(next.deviceUID) } else { mutes.remove(next.deviceUID) }
        schedulePersistence()
        applyGain()
        reconcileEngine()
        AppVolumeMixer.shared.republishSoftwareOutput()
    }

    private func applyGain() {
        guard let output else { return }
        SoftwareOutputGain.apply(Support.gain(level: output.volume, muted: output.muted),
                                 toDeviceUID: output.deviceUID)
    }

    private func schedulePersistence() {
        persistWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.flushPersistence() }
        persistWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    private func flushPersistence() {
        persistWork?.cancel()
        persistWork = nil
        UserDefaults.standard.set(levels, forKey: DefaultsKey.softwareVolumeLevels)
        UserDefaults.standard.set(mutes.sorted(), forKey: DefaultsKey.softwareVolumeMutedOutputs)
    }


    private func reconcileEngine(forceRebuild: Bool = false) {
        guard running, let output else {
            tearDownEngine()
            return
        }
        guard Support.needsEngine(level: output.volume, muted: output.muted) else {
            guard engine != nil, unityTeardown == nil else { return }
            let work = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.unityTeardown = nil
                guard let output = self.output,
                      !Support.needsEngine(level: output.volume, muted: output.muted) else { return }
                self.tearDownEngine()
            }
            unityTeardown = work
            DispatchQueue.main.asyncAfter(deadline: .now() + Support.unityTeardownDelay, execute: work)
            return
        }
        unityTeardown?.cancel()
        unityTeardown = nil
        if let engine, engine.deviceUID == output.deviceUID, !engine.requiresRebuild, !forceRebuild { return }
        buildEngine(for: output.deviceUID)
    }

    private func buildEngine(for uid: String) {
        guard !buildInFlight else {
            buildAgain = true
            return
        }
        guard #available(macOS 14.4, *) else { return }
        buildInFlight = true
        buildToken &+= 1
        let token = buildToken
        let excluded = Array(mixerTappedObjects)
        let gain = SoftwareOutputGain.box(forDeviceUID: uid)
        engineQueue.async { [weak self] in
            let result = SoftwareVolumeEngine.build(deviceUID: uid, excluding: excluded, gain: gain) {
                DispatchQueue.main.async { self?.engineInvalidated() }
            }
            DispatchQueue.main.async { self?.install(result, token: token, uid: uid, excluded: excluded) }
        }
    }

    private func install(_ result: SoftwareVolumeBuild, token: Int, uid: String, excluded: [AudioObjectID]) {
        buildInFlight = false
        let again = buildAgain
        buildAgain = false
        let wanted = token == buildToken && running && output?.deviceUID == uid
            && output.map { Support.needsEngine(level: $0.volume, muted: $0.muted) } == true
        switch result {
        case .running(let built):
            guard wanted else {
                engineQueue.async { built.stop() }
                if again { reconcileEngine() }
                return
            }
            let previous = engine
            engine = built
            needsPermission = false
            engineUnavailable = false
            renderWatch.reset()
            startRenderTimer()
            engineQueue.async { previous?.stop() }
            if Set(excluded) != mixerTappedObjects { pushExclusions() }
        case .refused, .failed:
            if let previous = engine, previous.requiresRebuild || previous.deviceUID != uid {
                engine = nil
                engineQueue.async { previous.stop() }
            }
            if wanted {
                if case .refused = result { needsPermission = true } else { engineUnavailable = true }
            }
        }
        if again { reconcileEngine() }
    }

    private func tearDownEngine() {
        unityTeardown?.cancel()
        unityTeardown = nil
        buildToken &+= 1
        renderTimer?.invalidate()
        renderTimer = nil
        guard let engine else { return }
        self.engine = nil
        engineQueue.async { engine.stop() }
    }

    private func engineInvalidated() {
        guard running, engine?.requiresRebuild == true else { return }
        rebuildOrGiveUp()
    }

    private func rebuildOrGiveUp() {
        if rebuildBudget.allows(at: ProcessInfo.processInfo.systemUptime) {
            reconcileEngine(forceRebuild: true)
        } else {
            tearDownEngine()
            engineUnavailable = true
        }
    }

    private func startRenderTimer() {
        renderTimer?.invalidate()
        let timer = Timer(timeInterval: Support.renderCheckInterval, repeats: true) { [weak self] _ in
            self?.checkRendering()
        }
        timer.tolerance = 0.5
        RunLoop.main.add(timer, forMode: .common)
        renderTimer = timer
    }

    private func checkRendering() {
        guard let engine else {
            renderTimer?.invalidate()
            renderTimer = nil
            return
        }
        if engine.requiresRebuild || renderWatch.observe(cycles: engine.renderCycles) == .stalled {
            renderWatch.reset()
            rebuildOrGiveUp()
        }
    }

    private func mixerTapsChanged(_ objects: Set<AudioObjectID>) {
        guard objects != mixerTappedObjects else { return }
        mixerTappedObjects = objects
        pushExclusions()
    }

    private func pushExclusions() {
        guard let engine else { return }
        let objects = Array(mixerTappedObjects)
        engineQueue.async { [weak self] in
            guard !engine.updateExclusions(objects) else { return }
            DispatchQueue.main.async {
                guard let self, self.engine === engine else { return }
                self.reconcileEngine(forceRebuild: true)
            }
        }
    }


    /// Claims a volume key press while this output is in charge. Main thread.
    func routeVolumeKey(_ nsEvent: NSEvent, flags: CGEventFlags) -> Bool {
        guard let press = BrightnessSupport.volumeKeyEvent(subtype: Int(nsEvent.subtype.rawValue),
                                                           data1: nsEvent.data1) else { return false }
        if !press.isKeyDown {
            guard heldKeys.remove(press.action) != nil else { return false }
            if clickOnRelease, heldKeys.isEmpty {
                clickOnRelease = false
                playClick()
            }
            return true
        }
        guard wantsVolumeKeys, output != nil else {
            return press.isRepeat && heldKeys.contains(press.action)
        }
        guard let fine = BrightnessSupport.volumeKeyFineness(
            option: flags.contains(.maskAlternate), shift: flags.contains(.maskShift),
            commandOrControl: !flags.isDisjoint(with: [.maskCommand, .maskControl])) else { return false }
        if press.isRepeat, !heldKeys.contains(press.action) { return false }
        heldKeys.insert(press.action)
        let precise = UserDefaults.standard.bool(forKey: DefaultsKey.preciseVolumeRollerEnabled)
        let applied: Bool
        switch press.action {
        case let .step(direction):
            applied = requestStep { NotchSupport.volumeLevel(current: $0, direction: direction, fine: fine || precise) }
        case .toggleMute:
            guard !press.isRepeat else { return true }
            applied = requestMuteToggle()
        }
        guard applied else { return true }
        clickOnRelease = PreciseVolumeRollerService.volumeFeedbackEnabled
            && output?.muted == false && !flags.contains(.maskShift)
        showLevel()
        return true
    }

    private func showLevel() {
        guard let output else { return }
        if NotchService.shared.showCurrentVolume() { return }
        BrightnessOSD.show(displayID: hudDisplay(for: output), level: output.volume,
                           kind: output.muted ? .mutedVolume : .volume)
    }

    private func hudDisplay(for output: SoftwareOutput) -> CGDirectDisplayID {
        let screens: [(id: UInt32, name: String)] = NSScreen.screens.compactMap { screen in
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
            else { return nil }
            return (number.uint32Value, screen.localizedName)
        }
        return BrightnessSupport.displayForAudioOutput(deviceName: output.deviceName, candidates: screens)
            ?? CGMainDisplayID()
    }

    private func playClick() {
        guard let output, !output.muted, let sound = Self.clickSound else { return }
        sound.stop()
        sound.volume = Support.gain(level: output.volume, muted: false)
        sound.playbackDeviceIdentifier = output.deviceUID
        sound.play()
    }
}


protocol SoftwareVolumeRendering: AnyObject {
    var deviceUID: String { get }
    var renderCycles: UInt64 { get }
    var requiresRebuild: Bool { get }
    func updateExclusions(_ objects: [AudioObjectID]) -> Bool
    func stop()
}

enum SoftwareVolumeBuild {
    case running(SoftwareVolumeRendering)
    case refused
    case failed
}

private final class SoftwareVolumeCycleCounter {
    private var bits: Int64 = 0
    var value: UInt64 { UInt64(bitPattern: OSAtomicAdd64Barrier(0, &bits)) }
    func increment() { _ = OSAtomicIncrement64Barrier(&bits) }
}

/// A muted tap on everything headed to one output, played back into it at the shared gain.
@available(macOS 14.4, *)
private final class SoftwareVolumeEngine: SoftwareVolumeRendering {
    let deviceUID: String
    private let gain: AtomicFloatBox
    private let onInvalidated: () -> Void
    private let rendering = AtomicFloatBox(1)
    private let invalidated = AtomicFloatBox(0)
    private let cycles = SoftwareVolumeCycleCounter()
    private let checkQueue = DispatchQueue(label: "com.vorssaint.utils.software-volume.format", qos: .userInitiated)
    private let lock = NSLock()
    private var stopped = false
    private var tapID = AudioObjectID(0)
    private var aggregateID = AudioObjectID(0)
    private var deviceID = AudioObjectID(0)
    private var ioProc: AudioDeviceIOProcID?
    private var format: MixerTapFormat?
    private var sampleRate: Double = 0
    private var listenerClient: UnsafeMutableRawPointer?
    private var registrations: [(AudioObjectID, AudioObjectPropertyAddress)] = []

    var renderCycles: UInt64 { cycles.value }
    var requiresRebuild: Bool { invalidated.value != 0 }

    private static let teardownQueue = DispatchQueue(label: "com.vorssaint.utils.software-volume.teardown",
                                                     qos: .utility)

    static func build(deviceUID: String, excluding mixerObjects: [AudioObjectID], gain: AtomicFloatBox,
                      onInvalidated: @escaping () -> Void) -> SoftwareVolumeBuild {
        let engine = SoftwareVolumeEngine(deviceUID: deviceUID, gain: gain, onInvalidated: onInvalidated)
        let result = engine.start(excluding: mixerObjects)
        if case .running = result { return result }
        engine.stop()
        return result
    }

    private init(deviceUID: String, gain: AtomicFloatBox, onInvalidated: @escaping () -> Void) {
        self.deviceUID = deviceUID
        self.gain = gain
        self.onInvalidated = onInvalidated
    }

    private func start(excluding mixerObjects: [AudioObjectID]) -> SoftwareVolumeBuild {
        guard let own = Self.ownProcessObject(),
              let device = Self.deviceID(forUID: deviceUID) else { return .failed }
        deviceID = device
        var tap = AudioObjectID(0)
        let excluded = Self.exclusions(own: own, mixer: mixerObjects)
        guard let tapUUID = createPrivateAudioTap(.deviceStreamExcluding, processes: excluded as [NSNumber],
                                                  deviceUID: deviceUID, name: "Vorssaint Volume",
                                                  muteBehavior: .mutedWhenTapped, id: &tap),
              tap != 0 else { return .refused }
        tapID = tap
        let tapUID = tapUUID.uuidString
        var description = AudioStreamBasicDescription()
        guard Self.read(tap, kAudioTapPropertyFormat, &description),
              let format = MixerTapFormat(description) else { return .failed }
        self.format = format

        let aggregate: [String: Any] = [
            kAudioAggregateDeviceNameKey: "Vorssaint Volume",
            kAudioAggregateDeviceUIDKey: UUID().uuidString,
            kAudioAggregateDeviceIsPrivateKey: true,
            kAudioAggregateDeviceMainSubDeviceKey: deviceUID,
            kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: deviceUID]],
            kAudioAggregateDeviceTapListKey: [[
                kAudioSubTapUIDKey: tapUID,
                kAudioSubTapDriftCompensationKey: true,
            ]],
            kAudioAggregateDeviceTapAutoStartKey: true,
        ]
        var aggregateID = AudioObjectID(0)
        guard AudioHardwareCreateAggregateDevice(aggregate as CFDictionary, &aggregateID) == noErr,
              aggregateID != 0 else { return .failed }
        self.aggregateID = aggregateID
        var rate: Float64 = 0
        guard Self.read(aggregateID, kAudioDevicePropertyNominalSampleRate, &rate), rate.isFinite, rate > 0
        else { return .failed }
        sampleRate = rate

        let tapChannels = format.channels
        let rendering = self.rendering
        let gain = self.gain
        let cycles = self.cycles
        let applied = MixerRender.AppliedGain()
        guard AudioDeviceCreateIOProcIDWithBlock(&ioProc, aggregateID, nil, { _, input, _, output, _ in
            cycles.increment()
            let outputs = UnsafeMutableAudioBufferListPointer(output)
            guard rendering.value != 0 else {
                MixerRender.silence(outputs)
                applied.reset()
                return
            }
            let inputs = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: input))
            guard let index = MixerRender.tapBufferIndex(in: inputs, tapChannels: tapChannels) else {
                MixerRender.silence(outputs)
                applied.reset()
                return
            }
            if MixerRender.render(source: inputs[index], into: outputs, gain: gain.value, rampingFrom: applied) == 0 {
                applied.reset()
            }
        }) == noErr, ioProc != nil else {
            ioProc = nil
            return .failed
        }
        guard listen() else { return .failed }
        guard AudioDeviceStart(aggregateID, ioProc) == noErr else { return .failed }
        return .running(self)
    }

    func updateExclusions(_ objects: [AudioObjectID]) -> Bool {
        let tap = lock.withLock { stopped ? 0 : tapID }
        guard tap != 0, let own = Self.ownProcessObject() else { return false }
        return updatePrivateAudioTap(tap, processes: Self.exclusions(own: own, mixer: objects) as [NSNumber])
    }

    func stop() {
        let teardown: (tap: AudioObjectID, aggregate: AudioObjectID, proc: AudioDeviceIOProcID?,
                       client: UnsafeMutableRawPointer?,
                       registrations: [(AudioObjectID, AudioObjectPropertyAddress)])? = lock.withLock {
            guard !stopped else { return nil }
            stopped = true
            rendering.value = 0
            defer {
                tapID = 0
                aggregateID = 0
                ioProc = nil
                listenerClient = nil
                registrations = []
            }
            return (tapID, aggregateID, ioProc, listenerClient, registrations)
        }
        guard let teardown else { return }
        if let proc = teardown.proc, teardown.aggregate != 0 {
            AudioDeviceStop(teardown.aggregate, proc)
        }
        Self.teardownQueue.async {
            if let client = teardown.client {
                for (object, stored) in teardown.registrations {
                    var address = stored
                    AudioObjectRemovePropertyListener(object, &address, Self.listener, client)
                }
                AudioListenerClients.forget(client)
            }
            if let proc = teardown.proc, teardown.aggregate != 0 {
                AudioDeviceDestroyIOProcID(teardown.aggregate, proc)
            }
            if teardown.aggregate != 0 { AudioHardwareDestroyAggregateDevice(teardown.aggregate) }
            if teardown.tap != 0 { AudioHardwareDestroyProcessTap(teardown.tap) }
        }
    }

    deinit { stop() }


    private func listen() -> Bool {
        let client = AudioListenerClients.reserve(for: self)
        listenerClient = client
        let watched: [(AudioObjectID, AudioObjectPropertySelector, AudioObjectPropertyScope)] = [
            (tapID, kAudioTapPropertyFormat, kAudioObjectPropertyScopeGlobal),
            (aggregateID, kAudioDevicePropertyNominalSampleRate, kAudioObjectPropertyScopeGlobal),
            (aggregateID, kAudioDevicePropertyStreamConfiguration, kAudioObjectPropertyScopeOutput),
            (deviceID, kAudioDevicePropertyDeviceIsAlive, kAudioObjectPropertyScopeGlobal),
            (deviceID, kAudioDevicePropertyNominalSampleRate, kAudioObjectPropertyScopeGlobal),
        ]
        for (object, selector, scope) in watched {
            var address = AudioObjectPropertyAddress(mSelector: selector, mScope: scope,
                                                     mElement: kAudioObjectPropertyElementMain)
            guard AudioObjectAddPropertyListener(object, &address, Self.listener, client) == noErr else { return false }
            registrations.append((object, address))
        }
        return true
    }

    private static let listener: AudioObjectPropertyListenerProc = { _, _, _, client in
        (AudioListenerClients.owner(of: client) as? SoftwareVolumeEngine)?.configurationMayHaveChanged()
        return noErr
    }

    private func configurationMayHaveChanged() {
        checkQueue.async { [weak self] in
            guard let self else { return }
            let current = self.lock.withLock { self.stopped || self.invalidated.value != 0 ? nil
                : (self.tapID, self.aggregateID, self.deviceID) }
            guard let current else { return }
            let (tap, aggregate, device) = current
            var description = AudioStreamBasicDescription()
            var rate: Float64 = 0
            var alive: UInt32 = 0
            let unchanged = Self.read(tap, kAudioTapPropertyFormat, &description)
                && MixerTapFormat(description) == self.format
                && Self.read(aggregate, kAudioDevicePropertyNominalSampleRate, &rate) && rate == self.sampleRate
                && Self.read(device, kAudioDevicePropertyDeviceIsAlive, &alive) && alive != 0
            guard !unchanged else { return }
            let notify = self.lock.withLock { () -> Bool in
                guard !self.stopped, self.invalidated.value == 0 else { return false }
                self.rendering.value = 0
                self.invalidated.value = 1
                return true
            }
            if notify { self.onInvalidated() }
        }
    }


    private static func exclusions(own: AudioObjectID, mixer: [AudioObjectID]) -> [AudioObjectID] {
        let live = Set(processObjects())
        return Array(Set(mixer.filter(live.contains)).union([own])).sorted()
    }

    private static func processObjects() -> [AudioObjectID] {
        var address = address(kAudioHardwarePropertyProcessObjectList)
        var size: UInt32 = 0
        let system = AudioObjectID(kAudioObjectSystemObject)
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return [] }
        var objects = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &objects) == noErr else { return [] }
        return Array(objects.prefix(Int(size) / MemoryLayout<AudioObjectID>.size))
    }

    private static func address(_ selector: AudioObjectPropertySelector,
                                _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal)
        -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private static func read<T>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector,
                                _ value: inout T) -> Bool {
        var address = address(selector)
        var size = UInt32(MemoryLayout<T>.size)
        return withUnsafeMutablePointer(to: &value) {
            AudioObjectGetPropertyData(object, &address, 0, nil, &size, $0) == noErr
        }
    }

    private static func ownProcessObject() -> AudioObjectID? {
        var address = address(kAudioHardwarePropertyTranslatePIDToProcessObject)
        var pid = ProcessInfo.processInfo.processIdentifier
        var object = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address,
                                                UInt32(MemoryLayout<pid_t>.size), &pid, &size, &object)
        return status == noErr && object != kAudioObjectUnknown ? object : nil
    }

    private static func deviceID(forUID uid: String) -> AudioObjectID? {
        var address = address(kAudioHardwarePropertyTranslateUIDToDevice)
        var identifier = uid as CFString
        var device = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        let status = withUnsafePointer(to: &identifier) { pointer in
            AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address,
                                       UInt32(MemoryLayout<CFString>.size), pointer, &size, &device)
        }
        return status == noErr && device != kAudioObjectUnknown ? device : nil
    }
}
