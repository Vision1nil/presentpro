//
//  SelfPracticeSessionViewModel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Combine
import Foundation

@MainActor
final class SelfPracticeSessionViewModel: ObservableObject {
    enum Phase: Equatable {
        case countdown(remaining: Int)
        case running
        case finished
        case error(message: String)
    }

    let config: SelfPracticeConfig

    @Published private(set) var phase: Phase = .countdown(remaining: 5)
    @Published private(set) var remainingSeconds: Int
    @Published private(set) var transcriptText: String = ""
    @Published private(set) var transcriptTokens: [TranscriptToken] = []

    private let practiceViewModel: PracticeViewModel
    private let speechService: SpeechTranscribing
    private let onFinish: (TranscriptRecord) -> Void
    private var countdownTask: Task<Void, Never>?
    private var timerTask: Task<Void, Never>?
    private var started = false

    init(config: SelfPracticeConfig,
         practiceViewModel: PracticeViewModel,
         speechService: SpeechTranscribing? = nil,
         onFinish: @escaping (TranscriptRecord) -> Void) {
        self.config = config
        self.practiceViewModel = practiceViewModel
        self.speechService = speechService ?? SpeechTranscriptionService()
        self.onFinish = onFinish
        self.remainingSeconds = config.durationSeconds

        self.speechService.onUpdate = { [weak self] update in
            guard let self else { return }
            self.transcriptText = update.fullText
            self.transcriptTokens = update.tokens
            if let error = update.errorMessage {
                self.phase = .error(message: error)
            }
        }
    }

    func startIfNeeded() {
        guard !started else { return }
        started = true

        practiceViewModel.refreshPermissionState()
        if !practiceViewModel.permissionState.isAuthorized {
            phase = .error(message: "Camera permission is required to start a session.")
            return
        }

        practiceViewModel.startSession()
        beginCountdown()
    }

    func endSession() {
        finishSession()
    }

    func stop() {
        countdownTask?.cancel()
        timerTask?.cancel()
        countdownTask = nil
        timerTask = nil
        speechService.stop()
        practiceViewModel.stopSession()
    }

    private func beginCountdown() {
        countdownTask?.cancel()
        countdownTask = Task { [weak self] in
            guard let self else { return }
            for remaining in stride(from: 5, through: 0, by: -1) {
                if Task.isCancelled { return }
                phase = .countdown(remaining: remaining)
                if remaining == 0 { break }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
            if Task.isCancelled { return }
            startSpeechAndTimer()
        }
    }

    private func startSpeechAndTimer() {
        do {
            try speechService.start()
        } catch {
            phase = .error(message: error.localizedDescription)
            return
        }

        remainingSeconds = config.durationSeconds
        phase = .running

        timerTask?.cancel()
        timerTask = Task { [weak self] in
            guard let self else { return }
            while remainingSeconds > 0 {
                if Task.isCancelled { return }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                remainingSeconds -= 1
            }
            if Task.isCancelled { return }
            finishSession()
        }
    }

    private func finishSession() {
        stop()
        phase = .finished

        let record = TranscriptRecord(subject: config.subject,
                                      prompt: config.prompt,
                                      durationSeconds: config.durationSeconds,
                                      fullText: transcriptText,
                                      tokens: transcriptTokens)
        onFinish(record)
    }
}
