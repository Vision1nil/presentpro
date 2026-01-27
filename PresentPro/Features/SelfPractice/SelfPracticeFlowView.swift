//
//  SelfPracticeFlowView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftData
import SwiftUI

struct SelfPracticeFlowView: View {
    enum Step: Equatable {
        case setup
        case session(config: SelfPracticeConfig)
        case review(record: TranscriptRecord)
    }

    let onUseRealtimePractice: () -> Void
    let onDone: () -> Void

    @EnvironmentObject private var session: AppSession
    @Environment(\.modelContext) private var modelContext
    @State private var step: Step = .setup
    @State private var saveErrorMessage: String?

    var body: some View {
        ZStack {
            switch step {
            case .setup:
                SelfPracticeSetupView(onStart: { config in
                    step = .session(config: config)
                }, onUseRealtimePractice: onUseRealtimePractice)
                .userShellPrefersTopBarHidden(false)

            case .session(let config):
                SelfPracticeSessionView(config: config, onFinish: { record in
                    saveRecord(record)
                    step = .review(record: record)
                }, onCancel: {
                    step = .setup
                })
                .userShellPrefersTopBarHidden(true)

            case .review(let record):
                TranscriptReviewView(record: record, onDone: {
                    onDone()
                    step = .setup
                }, onPracticeAgain: {
                    step = .setup
                })
                .userShellPrefersTopBarHidden(false)
            }

            if let message = saveErrorMessage {
                VStack(spacing: 10) {
                    Text("Couldn’t save transcript")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                        .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    Text(message)
                        .font(.system(.subheadline, design: .rounded).weight(.medium))
                        .foregroundStyle(PresentProTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .background(PresentProTheme.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
                )
                .padding(18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.22), value: step)
        .animation(.easeInOut(duration: 0.22), value: saveErrorMessage)
    }

    private func saveRecord(_ record: TranscriptRecord) {
        do {
            let store = TranscriptStore(modelContext: modelContext)
            try store.save(record: record)
            saveErrorMessage = nil
            let stats = SpeechStatsAnalyzer.analyze(record: record)
            Task {
                await session.recordPracticeSession(mode: .selfPractice,
                                                    durationSeconds: record.durationSeconds,
                                                    subject: record.subject,
                                                    stats: stats)
            }
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        SelfPracticeFlowView(onUseRealtimePractice: {}, onDone: {})
    }
    .modelContainer(for: [Item.self, TranscriptSession.self], inMemory: true)
    .environmentObject(AppSession(supabaseService: AuthSupabaseServicePreview()))
}
