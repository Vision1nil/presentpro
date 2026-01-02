//
//  GestureClassifier.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import Combine
import Foundation

struct GestureFeedback: Equatable {
    let type: GestureType
    let message: String
}

final class GestureClassifier: ObservableObject {
    @Published private(set) var currentGestures: Set<GestureType> = []
    @Published private(set) var currentFeedback: GestureFeedback?

    private let movementAnalyzer = MovementAnalyzer()
    private let nowProvider: () -> Date
    private var states: [GestureType: GestureState] = [:]
    private let activationDelay: TimeInterval = 0.7
    private let deactivationDelay: TimeInterval = 0.4
    private let minFeedbackDuration: TimeInterval = 1.0
    private var lastFeedback: GestureFeedback?
    private var lastFeedbackTime: Date?

    private let fidgetingThreshold: CGFloat = 0.02
    private let frozenThreshold: CGFloat = 0.005

    init(nowProvider: @escaping () -> Date = { Date() }) {
        self.nowProvider = nowProvider
    }

    func analyze(body: BodyPose?, leftHand: HandPose?, rightHand: HandPose?) {
        let now = nowProvider()
        var detected: Set<GestureType> = []

        let hands = [leftHand, rightHand].compactMap { $0 }
        if !hands.isEmpty {
            var totalFingers = 0
            for hand in hands {
                let nonThumbCount = GestureRules.extendedFingerCount(for: hand, includeThumb: false)
                let thumbDirection = GestureRules.thumbDirection(for: hand)
                if let thumbDirection, nonThumbCount <= 1 {
                    detected.insert(thumbDirection == .up ? .thumbsUp : .thumbsDown)
                    totalFingers += nonThumbCount
                } else {
                    totalFingers += GestureRules.extendedFingerCount(for: hand, includeThumb: true)
                }

                if let location = GestureRules.handLocation(for: hand, body: body) {
                    switch location {
                    case .aboveHead:
                        detected.insert(.handAboveHead)
                    case .atStomach:
                        detected.insert(.handAtStomach)
                    }
                }
            }

            if detected.contains(.thumbsUp) || detected.contains(.thumbsDown) {
                // Prefer explicit thumb gestures over finger counts.
            } else if let countType = fingerCountGesture(for: totalFingers) {
                detected.insert(countType)
            }
        }

        updateStates(detected: detected, now: now)
        updateFeedback(now: now)
    }

    func reset() {
        currentGestures.removeAll()
        currentFeedback = nil
        states.removeAll()
        movementAnalyzer.reset()
        lastFeedback = nil
        lastFeedbackTime = nil
    }

    private func updateStates(detected: Set<GestureType>, now: Date) {
        for gesture in GestureType.allCases {
            var state = states[gesture] ?? GestureState()
            let isDetected = detected.contains(gesture)

            if isDetected {
                if state.lastTrue == nil {
                    state.lastTrue = now
                }
                if !state.isActive,
                   let lastTrue = state.lastTrue,
                   now.timeIntervalSince(lastTrue) >= activationDelay {
                    state.isActive = true
                    state.lastChanged = now
                }
            } else {
                state.lastTrue = nil
                if state.isActive,
                   let lastChanged = state.lastChanged,
                   now.timeIntervalSince(lastChanged) >= deactivationDelay {
                    state.isActive = false
                    state.lastChanged = now
                }
            }

            states[gesture] = state
        }

        currentGestures = Set(states.compactMap { $0.value.isActive ? $0.key : nil })
    }

    private func updateFeedback(now: Date) {
        let priority: [GestureType] = [
            .thumbsDown,
            .thumbsUp,
            .fingers10,
            .fingers9,
            .fingers8,
            .fingers7,
            .fingers6,
            .fingers5,
            .fingers4,
            .fingers3,
            .fingers2,
            .fingers1,
            .handAboveHead,
            .handAtStomach
        ]

        if let selected = priority.first(where: { currentGestures.contains($0) }) {
            let nextFeedback = GestureFeedback(type: selected, message: selected.feedback)
            if nextFeedback != lastFeedback {
                lastFeedback = nextFeedback
                lastFeedbackTime = now
            }
            currentFeedback = nextFeedback
            return
        }

        if let lastFeedback,
           let lastFeedbackTime,
           now.timeIntervalSince(lastFeedbackTime) < minFeedbackDuration {
            currentFeedback = lastFeedback
        } else {
            currentFeedback = nil
        }
    }

    private func fingerCountGesture(for count: Int) -> GestureType? {
        switch count {
        case 1: return .fingers1
        case 2: return .fingers2
        case 3: return .fingers3
        case 4: return .fingers4
        case 5: return .fingers5
        case 6: return .fingers6
        case 7: return .fingers7
        case 8: return .fingers8
        case 9: return .fingers9
        case 10: return .fingers10
        default:
            return nil
        }
    }
}

private struct GestureState {
    var isActive = false
    var lastTrue: Date?
    var lastChanged: Date?
}
