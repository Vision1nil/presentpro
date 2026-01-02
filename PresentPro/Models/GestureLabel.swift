//
//  GestureLabel.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/1/26.
//

import Foundation

enum GestureCategory: String {
    case negative
    case positive
    case caution
    case neutral
}

enum GestureLabel: String, CaseIterable, Identifiable {
    // Negative (alert)
    case armsCrossed = "arms_crossed"
    case handsInPockets = "hands_in_pockets"
    case handsBehindBack = "hands_behind_back"
    case figLeaf = "fig_leaf"
    case selfTouchFace = "self_touch_face"
    case selfTouchNeck = "self_touch_neck"
    case armGripping = "arm_gripping"
    case slouching = "slouching"

    // Positive (reinforce)
    case openPosture = "open_posture"
    case steeple = "steeple"
    case openPalms = "open_palms"
    case precisionGrip = "precision_grip"
    case powerStance = "power_stance"

    // Caution (contextual)
    case pointing = "pointing"
    case fist = "fist"

    // Neutral (baseline)
    case neutral = "neutral"

    var id: String { rawValue }

    var category: GestureCategory {
        switch self {
        case .armsCrossed,
             .handsInPockets,
             .handsBehindBack,
             .figLeaf,
             .selfTouchFace,
             .selfTouchNeck,
             .armGripping,
             .slouching:
            return .negative
        case .openPosture,
             .steeple,
             .openPalms,
             .precisionGrip,
             .powerStance:
            return .positive
        case .pointing,
             .fist:
            return .caution
        case .neutral:
            return .neutral
        }
    }

    var displayName: String {
        switch self {
        case .armsCrossed: return "Arms Crossed"
        case .handsInPockets: return "Hands in Pockets"
        case .handsBehindBack: return "Hands Behind Back"
        case .figLeaf: return "Fig Leaf"
        case .selfTouchFace: return "Self Touch Face"
        case .selfTouchNeck: return "Self Touch Neck"
        case .armGripping: return "Arm Gripping"
        case .slouching: return "Slouching"
        case .openPosture: return "Open Posture"
        case .steeple: return "Steeple"
        case .openPalms: return "Open Palms"
        case .precisionGrip: return "Precision Grip"
        case .powerStance: return "Power Stance"
        case .pointing: return "Pointing"
        case .fist: return "Fist"
        case .neutral: return "Neutral"
        }
    }
}
