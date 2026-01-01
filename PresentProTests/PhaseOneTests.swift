//
//  PhaseOneTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation
import CoreMedia
import SwiftUI
import Testing
@testable import PresentPro

struct PhaseOneTests {

    @Test func permissionStateMapping() {
        #expect(CameraPermissionState(status: .authorized) == .authorized)
        #expect(CameraPermissionState(status: .denied) == .denied)
        #expect(CameraPermissionState(status: .restricted) == .restricted)
        #expect(CameraPermissionState(status: .notDetermined) == .notDetermined)
    }

    @Test func frameThrottlerHonorsInterval() {
        var throttler = FrameThrottler(minimumInterval: 0.1)
        #expect(throttler.shouldProcessFrame(now: 0.0))
        #expect(!throttler.shouldProcessFrame(now: 0.05))
        #expect(throttler.shouldProcessFrame(now: 0.12))
    }

    @Test func normalizePointFlipsYAxis() {
        let point = CGPoint(x: 0.25, y: 0.2)
        let normalized = BodyPose.normalize(point: point, mirrorX: false)
        #expect(normalized.x == 0.25)
        #expect(normalized.y == 0.8)
    }

    @Test func normalizePointMirrorsXAxis() {
        let point = CGPoint(x: 0.1, y: 0.5)
        let normalized = BodyPose.normalize(point: point, mirrorX: true)
        #expect(normalized.x == 0.9)
        #expect(normalized.y == 0.5)
    }

    @Test func skeletonGraphHasCoreEdges() {
        let hasLeftArm = SkeletonGraph.bodyEdges.contains { edge in
            edge.0 == .leftShoulder && edge.1 == .leftElbow
        }
        let hasRightArm = SkeletonGraph.bodyEdges.contains { edge in
            edge.0 == .rightShoulder && edge.1 == .rightElbow
        }
        #expect(hasLeftArm)
        #expect(hasRightArm)
        #expect(!SkeletonGraph.handEdges.isEmpty)
    }

    @Test @MainActor func practiceViewModelStartsAndStopsSession() {
        let permission = MockPermissionService(status: .authorized)
        let camera = MockCameraService()
        let pose = MockPoseDetectionService()

        let viewModel = PracticeViewModel(permissionService: permission,
                                           cameraService: camera,
                                           poseService: pose)

        viewModel.startSession()
        #expect(viewModel.isSessionRunning)
        #expect(camera.startCallCount == 1)

        viewModel.stopSession()
        #expect(!viewModel.isSessionRunning)
        #expect(camera.stopCallCount == 1)
        #expect(pose.resetCallCount == 1)
    }

    @Test @MainActor func requestPermissionUpdatesState() async {
        let permission = MockPermissionService(status: .notDetermined, requestResult: true)
        let viewModel = PracticeViewModel(permissionService: permission,
                                           cameraService: MockCameraService(),
                                           poseService: MockPoseDetectionService())

        #expect(viewModel.permissionState == .notDetermined)
        await viewModel.requestPermission()
        #expect(viewModel.permissionState == .authorized)
    }
}

private final class MockPermissionService: CameraPermissionServicing {
    private let status: AVAuthorizationStatus
    private let requestResult: Bool

    init(status: AVAuthorizationStatus, requestResult: Bool = true) {
        self.status = status
        self.requestResult = requestResult
    }

    func authorizationStatus() -> AVAuthorizationStatus {
        status
    }

    func requestAccess() async -> Bool {
        requestResult
    }
}

private final class MockCameraService: CameraFrameProviding {
    let session = AVCaptureSession()
    var onFrame: ((CMSampleBuffer) -> Void)?

    private(set) var startCallCount = 0
    private(set) var stopCallCount = 0
    var shouldThrowOnStart = false

    func start() throws {
        startCallCount += 1
        if shouldThrowOnStart {
            throw CameraServiceError.cameraUnavailable
        }
    }

    func stop() {
        stopCallCount += 1
    }
}

private final class MockPoseDetectionService: PoseDetecting {
    var onPoseUpdate: ((BodyPose?, HandPose?, HandPose?) -> Void)?
    var onError: ((Error) -> Void)?
    var onDebugUpdate: ((PoseDebugInfo) -> Void)?
    private(set) var resetCallCount = 0
    private(set) var minimumInterval: Double?

    func process(sampleBuffer: CMSampleBuffer) {}

    func reset() {
        resetCallCount += 1
    }

    func setMinimumInterval(_ interval: Double) {
        minimumInterval = interval
    }
}
