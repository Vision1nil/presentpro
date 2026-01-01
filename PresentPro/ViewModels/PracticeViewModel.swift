//
//  PracticeViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import Combine
import CoreGraphics
import SwiftUI

final class PracticeViewModel: ObservableObject {
    @Published var permissionState: CameraPermissionState
    @Published var isSessionRunning = false
    @Published var showSkeleton = true
    @Published var bodyPose: BodyPose?
    @Published var leftHandPose: HandPose?
    @Published var rightHandPose: HandPose?
    @Published var errorMessage: String?
    @Published var debugFrameCount = 0
    @Published var debugVisionError: String?
    @Published var debugBodyObservations = 0
    @Published var debugHandObservations = 0
    @Published var debugBodyConfidence: Float?
    @Published var debugPoseUpdateCount = 0
    @Published var zoomRange: ClosedRange<CGFloat> = 0.5...3.0
    @Published var zoomFactor: CGFloat = 1.0
    @Published var showFramingGuide = true
    @Published var showDebugHUD = true

    let cameraService: CameraFrameProviding
    private let permissionService: CameraPermissionServicing
    private let poseService: PoseDetecting
    private var thermalObserver: NSObjectProtocol?

    init(permissionService: CameraPermissionServicing = CameraPermissionService(),
         cameraService: CameraFrameProviding = CameraService(),
         poseService: PoseDetecting = PoseDetectionService()) {
        self.permissionService = permissionService
        self.cameraService = cameraService
        self.poseService = poseService
        self.permissionState = CameraPermissionState(status: permissionService.authorizationStatus())

        self.cameraService.onFrame = { [weak self] sampleBuffer in
            guard let self else { return }
            DispatchQueue.main.async {
                self.debugFrameCount += 1
            }
            self.poseService.process(sampleBuffer: sampleBuffer)
        }

        self.poseService.onPoseUpdate = { [weak self] body, leftHand, rightHand in
            guard let self else { return }
            self.bodyPose = body
            self.leftHandPose = leftHand
            self.rightHandPose = rightHand
            self.debugPoseUpdateCount += 1
        }
        self.poseService.onError = { [weak self] error in
            guard let self else { return }
            self.debugVisionError = error.localizedDescription
        }
        self.poseService.onDebugUpdate = { [weak self] info in
            guard let self else { return }
            self.debugBodyObservations = info.bodyObservations
            self.debugHandObservations = info.handObservations
            self.debugBodyConfidence = info.bodyConfidence
        }

        updateThermalState()
        thermalObserver = NotificationCenter.default.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification,
                                                                 object: nil,
                                                                 queue: .main) { [weak self] _ in
            self?.updateThermalState()
        }
    }

    deinit {
        if let thermalObserver {
            NotificationCenter.default.removeObserver(thermalObserver)
        }
    }

    func refreshPermissionState() {
        permissionState = CameraPermissionState(status: permissionService.authorizationStatus())
    }

    func requestPermission() async {
        let granted = await permissionService.requestAccess()
        permissionState = granted ? .authorized : .denied
    }

    func startSession() {
        guard permissionState.isAuthorized else { return }

        do {
            try cameraService.start()
            isSessionRunning = true
            zoomFactor = min(max(zoomFactor, zoomRange.lowerBound), zoomRange.upperBound)
            cameraService.setZoomFactor(zoomFactor)
        } catch {
            errorMessage = (error as? CameraServiceError)?.errorDescription ?? error.localizedDescription
        }
    }

    func stopSession() {
        cameraService.stop()
        poseService.reset()
        isSessionRunning = false
    }

    func updateZoomFactor(_ factor: CGFloat) {
        let clamped = min(max(factor, zoomRange.lowerBound), zoomRange.upperBound)
        zoomFactor = clamped
        cameraService.setZoomFactor(clamped)
    }

    private func updateThermalState() {
        let state = ProcessInfo.processInfo.thermalState
        let interval: Double
        switch state {
        case .nominal:
            interval = 1.0 / 15.0
        case .fair:
            interval = 1.0 / 10.0
        case .serious:
            interval = 1.0 / 6.0
        case .critical:
            interval = 1.0 / 4.0
        @unknown default:
            interval = 1.0 / 10.0
        }
        poseService.setMinimumInterval(interval)
    }
}
