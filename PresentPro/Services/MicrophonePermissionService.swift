//
//  MicrophonePermissionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import AVFoundation

enum MicrophonePermissionState: Equatable {
    case notDetermined
    case authorized
    case denied

    init(permission: AVAudioSession.RecordPermission) {
        switch permission {
        case .granted:
            self = .authorized
        case .denied:
            self = .denied
        case .undetermined:
            self = .notDetermined
        @unknown default:
            self = .denied
        }
    }

    var isAuthorized: Bool { self == .authorized }
}

protocol MicrophonePermissionServicing {
    func recordPermission() -> AVAudioSession.RecordPermission
    func requestPermission() async -> Bool
}

struct MicrophonePermissionService: MicrophonePermissionServicing {
    func recordPermission() -> AVAudioSession.RecordPermission {
        AVAudioSession.sharedInstance().recordPermission
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}

