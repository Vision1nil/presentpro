//
//  GestureEvent.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import Foundation

struct GestureEvent: Identifiable, Equatable {
    let id: UUID
    let type: GestureType
    let startTime: Date
    let endTime: Date?

    init(type: GestureType, startTime: Date, endTime: Date? = nil, id: UUID = UUID()) {
        self.type = type
        self.startTime = startTime
        self.endTime = endTime
        self.id = id
    }
}

enum GestureType: String, CaseIterable {
    case armsCrossed
    case handsHidden
    case openPosture
    case fidgeting
    case frozenStance

    var displayName: String {
        switch self {
        case .armsCrossed: return "Arms Crossed"
        case .handsHidden: return "Hands Hidden"
        case .openPosture: return "Open Posture"
        case .fidgeting: return "Fidgeting"
        case .frozenStance: return "Frozen Stance"
        }
    }

    var feedback: String {
        switch self {
        case .armsCrossed:
            return "Try opening your arms to appear more confident."
        case .handsHidden:
            return "Keep your hands visible to build trust."
        case .openPosture:
            return "Great open posture!"
        case .fidgeting:
            return "Slow your movements for clarity."
        case .frozenStance:
            return "Add purposeful gestures to emphasize key points."
        }
    }

    var isNegative: Bool {
        switch self {
        case .openPosture:
            return false
        case .armsCrossed, .handsHidden, .fidgeting, .frozenStance:
            return true
        }
    }
}
