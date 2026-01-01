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
    private let activationDelay: TimeInterval = 1.0
    private let deactivationDelay: TimeInterval = 0.5

    private let fidgetingThreshold: CGFloat = 0.03
    private let frozenThreshold: CGFloat = 0.002

    init(nowProvider: @escaping () -> Date = { Date() }) {
        self.nowProvider = nowProvider
    }

    func analyze(body: BodyPose?) {
        let now = nowProvider()
        var detected: Set<GestureType> = []

        if let body {
            if GestureRules.isArmsCrossed(body) { detected.insert(.armsCrossed) }
            if GestureRules.isHandsHidden(body) { detected.insert(.handsHidden) }
            if GestureRules.isOpenPosture(body) { detected.insert(.openPosture) }
        }

        if let body, GestureRules.isBodyVisible(body),
           let metrics = movementAnalyzer.update(body: body),
           detected.isEmpty {
            if metrics.variance > fidgetingThreshold {
                detected.insert(.fidgeting)
            } else if metrics.variance < frozenThreshold {
                detected.insert(.frozenStance)
            }
        }

        updateStates(detected: detected, now: now)
        updateFeedback()
    }

    func reset() {
        currentGestures.removeAll()
        currentFeedback = nil
        states.removeAll()
        movementAnalyzer.reset()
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

    private func updateFeedback() {
        let priority: [GestureType] = [
            .armsCrossed,
            .handsHidden,
            .fidgeting,
            .frozenStance,
            .openPosture
        ]

        if let selected = priority.first(where: { currentGestures.contains($0) }) {
            currentFeedback = GestureFeedback(type: selected, message: selected.feedback)
            return
        }

        currentFeedback = nil
    }
}

private struct GestureState {
    var isActive = false
    var lastTrue: Date?
    var lastChanged: Date?
}
