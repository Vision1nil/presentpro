//
//  CameraService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import AVFoundation

enum CameraServiceError: LocalizedError, Equatable {
    case cameraUnavailable
    case cannotAddInput
    case cannotAddOutput

    var errorDescription: String? {
        switch self {
        case .cameraUnavailable:
            return "Front camera is unavailable."
        case .cannotAddInput:
            return "Unable to configure camera input."
        case .cannotAddOutput:
            return "Unable to configure camera output."
        }
    }
}

protocol CameraFrameProviding: AnyObject {
    var session: AVCaptureSession { get }
    var onFrame: ((CMSampleBuffer) -> Void)? { get set }
    func start() throws
    func stop()
}

final class CameraService: NSObject, CameraFrameProviding {
    let session = AVCaptureSession()
    var onFrame: ((CMSampleBuffer) -> Void)?

    private let sessionQueue = DispatchQueue(label: "presentpro.camera.session")
    private let outputQueue = DispatchQueue(label: "presentpro.camera.output")
    private var isConfigured = false
    private let videoOutput = AVCaptureVideoDataOutput()

    func start() throws {
        try configureIfNeeded()
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    private func configureIfNeeded() throws {
        guard !isConfigured else { return }

        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                   for: .video,
                                                   position: .front) else {
            session.commitConfiguration()
            throw CameraServiceError.cameraUnavailable
        }

        let input = try AVCaptureDeviceInput(device: camera)
        guard session.canAddInput(input) else {
            session.commitConfiguration()
            throw CameraServiceError.cannotAddInput
        }
        session.addInput(input)

        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: outputQueue)

        guard session.canAddOutput(videoOutput) else {
            session.commitConfiguration()
            throw CameraServiceError.cannotAddOutput
        }
        session.addOutput(videoOutput)

        if let connection = videoOutput.connection(with: .video) {
            if #available(iOS 17.0, *) {
                if connection.isVideoRotationAngleSupported(90) {
                    connection.videoRotationAngle = 90
                } else if connection.isVideoOrientationSupported {
                    connection.videoOrientation = .portrait
                }
            } else {
                connection.videoOrientation = .portrait
            }
            connection.isVideoMirrored = false
        }

        session.commitConfiguration()
        isConfigured = true
    }
}

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        onFrame?(sampleBuffer)
    }
}
