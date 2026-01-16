//
//  TranscriptRecord.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import Foundation

struct TranscriptRecord: Codable, Equatable, Sendable, Identifiable {
    let id: UUID
    let createdAt: Date
    let subject: PracticeSubject
    let prompt: String
    let durationSeconds: Int
    let fullText: String
    let tokens: [TranscriptToken]

    init(id: UUID = UUID(),
         createdAt: Date = Date(),
         subject: PracticeSubject,
         prompt: String,
         durationSeconds: Int,
         fullText: String,
         tokens: [TranscriptToken]) {
        self.id = id
        self.createdAt = createdAt
        self.subject = subject
        self.prompt = prompt
        self.durationSeconds = durationSeconds
        self.fullText = fullText
        self.tokens = tokens
    }
}

