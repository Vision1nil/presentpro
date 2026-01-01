//
//  GestureRules.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics

enum GestureRules {
    static func isBodyVisible(_ body: BodyPose) -> Bool {
        let required: [BodyJoint] = [.neck, .leftShoulder, .rightShoulder]
        let hasRequired = required.allSatisfy { body.points[$0] != nil }
        return hasRequired && body.points.count >= 6 && body.confidence > 0.2
    }

    static func framingHint(for body: BodyPose) -> FramingHint {
        let points = body.points.values
        guard !points.isEmpty else { return .moveBack }

        let xs = points.map(\.x)
        let ys = points.map(\.y)
        let minX = xs.min() ?? 0
        let maxX = xs.max() ?? 1
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 1
        let height = maxY - minY
        let width = maxX - minX

        if body.points.count < 6 {
            return .moveBack
        }

        if height < 0.3 && width < 0.3 {
            return .moveCloser
        }
        if height > 0.85 || width > 0.85 {
            return .moveBack
        }

        return .none
    }

    static func isArmsCrossed(_ body: BodyPose) -> Bool {
        guard let lw = body.points[.leftWrist],
              let rw = body.points[.rightWrist],
              let le = body.points[.leftElbow],
              let re = body.points[.rightElbow],
              let ls = body.points[.leftShoulder],
              let rs = body.points[.rightShoulder] else {
            return false
        }

        let shoulderWidth = distance(ls, rs)
        let wristsClose = distance(lw, rw) < shoulderWidth * 1.1
        let leftNearRightElbow = distance(lw, re) < shoulderWidth * 0.9
        let rightNearLeftElbow = distance(rw, le) < shoulderWidth * 0.9
        let wristInTorso = (min(ls.x, rs.x)...max(ls.x, rs.x)).contains(lw.x)
            || (min(ls.x, rs.x)...max(ls.x, rs.x)).contains(rw.x)

        if wristsClose && wristInTorso && (leftNearRightElbow || rightNearLeftElbow) {
            return true
        }

        let shouldersMidY = (ls.y + rs.y) / 2
        let wristsNearShoulders = abs(lw.y - shouldersMidY) < 0.25 && abs(rw.y - shouldersMidY) < 0.25
        let wristsInTorso = (min(ls.x, rs.x)...max(ls.x, rs.x)).contains(lw.x)
            && (min(ls.x, rs.x)...max(ls.x, rs.x)).contains(rw.x)

        return wristsClose && wristsInTorso && wristsNearShoulders
    }

    static func isHandsHidden(_ body: BodyPose) -> Bool {
        guard let lw = body.points[.leftWrist],
              let rw = body.points[.rightWrist],
              let lh = body.points[.leftHip],
              let rh = body.points[.rightHip] else {
            return false
        }

        let hipWidth = distance(lh, rh)
        let leftHidden = lw.y > lh.y - 0.05 && distance(lw, lh) < hipWidth * 0.8
        let rightHidden = rw.y > rh.y - 0.05 && distance(rw, rh) < hipWidth * 0.8
        return leftHidden || rightHidden
    }

    static func isOpenPosture(_ body: BodyPose) -> Bool {
        guard let lw = body.points[.leftWrist],
              let rw = body.points[.rightWrist],
              let ls = body.points[.leftShoulder],
              let rs = body.points[.rightShoulder],
              let lh = body.points[.leftHip],
              let rh = body.points[.rightHip] else {
            return false
        }

        let shoulderWidth = distance(ls, rs)
        let handsWide = distance(lw, rw) > shoulderWidth * 1.05
        let hipY = (lh.y + rh.y) / 2
        let handsVisible = lw.y < hipY && rw.y < hipY

        return handsWide && handsVisible && !isArmsCrossed(body)
    }

    static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = a.x - b.x
        let dy = a.y - b.y
        return sqrt(dx * dx + dy * dy)
    }
}

enum FramingHint: Equatable {
    case none
    case moveBack
    case moveCloser

    var message: String {
        switch self {
        case .none:
            return ""
        case .moveBack:
            return "Move back so your full upper body is visible."
        case .moveCloser:
            return "Move closer so your body fills the frame."
        }
    }
}
