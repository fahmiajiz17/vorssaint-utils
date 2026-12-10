// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

#ifndef VORSSAINT_CORE_AUDIO_TAP_COMPAT_H
#define VORSSAINT_CORE_AUDIO_TAP_COMPAT_H

#import <Foundation/Foundation.h>
#import <CoreAudio/AudioHardwareTapping.h>
#import <CoreAudio/CATapDescription.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, VorssaintTapMode) {
    VorssaintTapModeStereoMixdown,
    VorssaintTapModeStereoGlobalExcluding,
    VorssaintTapModeDeviceStream,
    VorssaintTapModeDeviceStreamExcluding,
};

// Early Sonoma lacks the Swift convenience initializers, even though the SDK
// marks them available in 14.0. Keep the class lookup and its ObjC messages
// inside the feature's 14.4 path so dyld can still load the executable.
static inline CATapDescription * _Nullable VorssaintPrivateTapDescription(
    VorssaintTapMode mode, NSArray<NSNumber *> *processes, NSString * _Nullable deviceUID,
    NSString * _Nullable name, CATapMuteBehavior muteBehavior)
    API_AVAILABLE(macos(14.4)) {
    Class tapClass = NSClassFromString(@"CATapDescription");
    CATapDescription *description = nil;
    switch (mode) {
        case VorssaintTapModeStereoMixdown:
            description = [[tapClass alloc] initStereoMixdownOfProcesses:processes];
            break;
        case VorssaintTapModeStereoGlobalExcluding:
            description = [[tapClass alloc] initStereoGlobalTapButExcludeProcesses:processes];
            break;
        case VorssaintTapModeDeviceStream:
            if (!deviceUID) return nil;
            description = [[tapClass alloc] initWithProcesses:processes andDeviceUID:deviceUID withStream:0];
            break;
        case VorssaintTapModeDeviceStreamExcluding:
            if (!deviceUID) return nil;
            description = [[tapClass alloc] initWithProcesses:processes andDeviceUID:deviceUID withStream:0];
            description.exclusive = YES;
            break;
    }

    if (name) description.name = name;
    description.privateTap = YES;
    description.muteBehavior = muteBehavior;
    return description;
}

static inline NSUUID * _Nullable VorssaintCreatePrivateTap(
    VorssaintTapMode mode, NSArray<NSNumber *> *processes, NSString * _Nullable deviceUID,
    NSString * _Nullable name, CATapMuteBehavior muteBehavior, AudioObjectID *tapID)
    NS_SWIFT_NAME(createPrivateAudioTap(_:processes:deviceUID:name:muteBehavior:id:))
    API_AVAILABLE(macos(14.4)) {
    CATapDescription *description = VorssaintPrivateTapDescription(mode, processes, deviceUID, name, muteBehavior);
    NSUUID *uuid = description.UUID;
    if (!uuid) return nil;
    AudioObjectID tap = kAudioObjectUnknown;
    if (AudioHardwareCreateProcessTap(description, &tap) != noErr || tap == kAudioObjectUnknown) return nil;
    *tapID = tap;
    return uuid;
}

static inline BOOL VorssaintUpdatePrivateTapProcesses(AudioObjectID tapID, NSArray<NSNumber *> *processes)
    NS_SWIFT_NAME(updatePrivateAudioTap(_:processes:))
    API_AVAILABLE(macos(14.4)) {
    AudioObjectPropertyAddress address = {
        kAudioTapPropertyDescription, kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMain
    };
    CFTypeRef current = NULL;
    UInt32 size = sizeof(current);
    if (AudioObjectGetPropertyData(tapID, &address, 0, NULL, &size, &current) != noErr || !current) return NO;
    CATapDescription *description = (__bridge_transfer CATapDescription *)current;
    description.processes = processes;
    CFTypeRef updated = (__bridge CFTypeRef)description;
    return AudioObjectSetPropertyData(tapID, &address, 0, NULL, sizeof(updated), &updated) == noErr;
}

NS_ASSUME_NONNULL_END

#endif
