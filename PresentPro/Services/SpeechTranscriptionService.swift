//
//  SpeechTranscriptionService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import AVFoundation
import Speech

@MainActor
final class SpeechTranscriptionService: NSObject, SpeechTranscribing {
    enum ServiceError: LocalizedError {
        case recognizerUnavailable
        case onDeviceNotSupported

        var errorDescription: String? {
            switch self {
            case .recognizerUnavailable:
                return "Speech recognition isn’t available right now."
            case .onDeviceNotSupported:
                return "On-device speech recognition isn’t available for this language."
            }
        }
    }

    var onUpdate: ((SpeechTranscriptionUpdate) -> Void)?
    var onAvailabilityChange: ((Bool) -> Void)?

    private let audioSession: AVAudioSession
    private let audioEngine = AVAudioEngine()
    private let locale: Locale
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var lastUpdateAt: CFAbsoluteTime = 0
    private var latestUpdate = SpeechTranscriptionUpdate()

    init(audioSession: AVAudioSession = .sharedInstance(), locale: Locale = .current) {
        self.audioSession = audioSession
        self.locale = locale
        super.init()
    }

    func reset() {
        latestUpdate = SpeechTranscriptionUpdate()
    }

    func start() throws {
        stop()
        reset()

        let recognizer = SFSpeechRecognizer(locale: locale)
        guard let recognizer else {
            throw ServiceError.recognizerUnavailable
        }
        guard recognizer.isAvailable else {
            onAvailabilityChange?(false)
            throw ServiceError.recognizerUnavailable
        }

        if !recognizer.supportsOnDeviceRecognition {
            throw ServiceError.onDeviceNotSupported
        }

        onAvailabilityChange?(true)
        self.recognizer = recognizer

        try configureAudioSession()

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        self.request = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                let tokens = result.bestTranscription.segments.map { segment in
                    TranscriptToken(timeOffsetSeconds: segment.timestamp,
                                   durationSeconds: segment.duration,
                                   text: segment.substring)
                }

                self.latestUpdate = SpeechTranscriptionUpdate(fullText: result.bestTranscription.formattedString,
                                                              tokens: tokens,
                                                              isFinal: result.isFinal,
                                                              errorMessage: nil)
                self.emitThrottledUpdate(isFinal: result.isFinal)
            }

            if let error {
                self.latestUpdate = SpeechTranscriptionUpdate(fullText: self.latestUpdate.fullText,
                                                              tokens: self.latestUpdate.tokens,
                                                              isFinal: true,
                                                              errorMessage: error.localizedDescription)
                self.onUpdate?(self.latestUpdate)
                self.stop()
            }
        }
    }

    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)

        request?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
    }

    private func configureAudioSession() throws {
        try audioSession.setCategory(.playAndRecord,
                                     mode: .spokenAudio,
                                     options: [.defaultToSpeaker, .allowBluetoothHFP])
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    private func emitThrottledUpdate(isFinal: Bool) {
        let now = CFAbsoluteTimeGetCurrent()
        if isFinal || now - lastUpdateAt > 0.22 {
            lastUpdateAt = now
            onUpdate?(latestUpdate)
        }
    }
}
