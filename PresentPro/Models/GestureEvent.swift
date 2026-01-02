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
    case thumbsUp
    case thumbsDown
    case fingers1
    case fingers2
    case fingers3
    case fingers4
    case fingers5
    case fingers6
    case fingers7
    case fingers8
    case fingers9
    case fingers10
    case handAboveHead
    case handAtStomach

    var displayName: String {
        switch self {
        case .thumbsUp: return "Thumbs Up"
        case .thumbsDown: return "Thumbs Down"
        case .fingers1: return "1 Finger"
        case .fingers2: return "2 Fingers"
        case .fingers3: return "3 Fingers"
        case .fingers4: return "4 Fingers"
        case .fingers5: return "5 Fingers"
        case .fingers6: return "6 Fingers"
        case .fingers7: return "7 Fingers"
        case .fingers8: return "8 Fingers"
        case .fingers9: return "9 Fingers"
        case .fingers10: return "10 Fingers"
        case .handAboveHead: return "Hand Above Head"
        case .handAtStomach: return "Hand At Stomach"
        }
    }

    var feedback: String {
        switch self {
        case .thumbsUp:
            return "Thumbs up detected."
        case .thumbsDown:
            return "Thumbs down detected."
        case .fingers1:
            return "Holding up 1 finger."
        case .fingers2:
            return "Holding up 2 fingers."
        case .fingers3:
            return "Holding up 3 fingers."
        case .fingers4:
            return "Holding up 4 fingers."
        case .fingers5:
            return "Holding up 5 fingers."
        case .fingers6:
            return "Holding up 6 fingers."
        case .fingers7:
            return "Holding up 7 fingers."
        case .fingers8:
            return "Holding up 8 fingers."
        case .fingers9:
            return "Holding up 9 fingers."
        case .fingers10:
            return "Holding up 10 fingers."
        case .handAboveHead:
            return "Hand is above your head."
        case .handAtStomach:
            return "Hand is at stomach level."
        }
    }

    var isNegative: Bool {
        switch self {
        case .thumbsUp,
             .fingers1,
             .fingers2,
             .fingers3,
             .fingers4,
             .fingers5,
             .fingers6,
             .fingers7,
             .fingers8,
             .fingers9,
             .fingers10:
            return false
        case .thumbsDown,
             .handAboveHead,
             .handAtStomach:
            return false
        }
    }
}
