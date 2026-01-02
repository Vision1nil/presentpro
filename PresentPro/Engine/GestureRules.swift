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
              let ls = body.points[.leftShoulder],
              let rs = body.points[.rightShoulder] else {
            return false
        }

        let shoulderWidth = distance(ls, rs)
        let torsoMinX = min(ls.x, rs.x)
        let torsoMaxX = max(ls.x, rs.x)
        let torsoMidX = (ls.x + rs.x) / 2
        let shoulderMidY = (ls.y + rs.y) / 2

        let wristsClose = distance(lw, rw) < shoulderWidth * 0.85
        let wristsInsideTorso = (torsoMinX - 0.1...torsoMaxX + 0.1).contains(lw.x)
            && (torsoMinX - 0.1...torsoMaxX + 0.1).contains(rw.x)
        let wristsBelowShoulders = lw.y > shoulderMidY - 0.05 && rw.y > shoulderMidY - 0.05
        let wristsNearMidline = abs(lw.x - torsoMidX) < shoulderWidth * 0.55
            && abs(rw.x - torsoMidX) < shoulderWidth * 0.55

        if wristsClose && wristsInsideTorso && wristsBelowShoulders && wristsNearMidline {
            return true
        }

        if let le = body.points[.leftElbow], let re = body.points[.rightElbow] {
            let leftNearRightElbow = distance(lw, re) < shoulderWidth * 0.95
            let rightNearLeftElbow = distance(rw, le) < shoulderWidth * 0.95
            if wristsInsideTorso && (leftNearRightElbow || rightNearLeftElbow) {
                return true
            }
        }

        return false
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

    static func extendedFingerCount(for hand: HandPose, includeThumb: Bool = true) -> Int {
        guard let wrist = hand.points[.wrist] else { return 0 }

        var count = 0
        if includeThumb,
           isFingerExtended(wrist: wrist, mcp: hand.points[.thumbMP], tip: hand.points[.thumbTip], ratio: 1.15) {
            count += 1
        }
        if isFingerExtended(wrist: wrist, mcp: hand.points[.indexMCP], tip: hand.points[.indexTip], ratio: 1.2) {
            count += 1
        }
        if isFingerExtended(wrist: wrist, mcp: hand.points[.middleMCP], tip: hand.points[.middleTip], ratio: 1.2) {
            count += 1
        }
        if isFingerExtended(wrist: wrist, mcp: hand.points[.ringMCP], tip: hand.points[.ringTip], ratio: 1.2) {
            count += 1
        }
        if isFingerExtended(wrist: wrist, mcp: hand.points[.littleMCP], tip: hand.points[.littleTip], ratio: 1.2) {
            count += 1
        }
        return count
    }

    static func thumbDirection(for hand: HandPose) -> ThumbDirection? {
        guard let wrist = hand.points[.wrist],
              let thumbTip = hand.points[.thumbTip],
              let thumbIP = hand.points[.thumbIP],
              let thumbMP = hand.points[.thumbMP] else {
            return nil
        }

        let extended = isFingerExtended(wrist: wrist, mcp: thumbMP, tip: thumbTip, ratio: 1.15)
        guard extended else { return nil }

        if thumbTip.y < thumbIP.y - 0.02 && thumbIP.y < thumbMP.y {
            return .up
        }
        if thumbTip.y > thumbIP.y + 0.02 && thumbIP.y > thumbMP.y {
            return .down
        }
        return nil
    }

    static func handLocation(for hand: HandPose, body: BodyPose?) -> HandLocation? {
        guard let wrist = hand.points[.wrist] else { return nil }
        guard let body else { return nil }

        let headCandidates: [CGPoint] = [
            body.points[.nose],
            body.points[.leftEye],
            body.points[.rightEye],
            body.points[.leftEar],
            body.points[.rightEar],
            body.points[.neck]
        ].compactMap { $0 }

        let headTopY = headCandidates.map(\.y).min() ?? body.points[.neck]?.y
        let shoulderY = average(body.points[.leftShoulder], body.points[.rightShoulder])?.y
        let hipY = average(body.points[.leftHip], body.points[.rightHip])?.y

        if let headTopY, wrist.y < headTopY - 0.05 {
            return .aboveHead
        }
        if let shoulderY, let hipY, wrist.y > shoulderY + 0.05 && wrist.y < hipY - 0.05 {
            return .atStomach
        }

        return nil
    }

    private static func isFingerExtended(wrist: CGPoint,
                                         mcp: CGPoint?,
                                         tip: CGPoint?,
                                         ratio: CGFloat) -> Bool {
        guard let mcp, let tip else { return false }
        let wristToTip = distance(wrist, tip)
        let wristToMcp = distance(wrist, mcp)
        return wristToTip > wristToMcp * ratio
    }

    private static func average(_ a: CGPoint?, _ b: CGPoint?) -> CGPoint? {
        guard let a, let b else { return nil }
        return CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }
}

enum ThumbDirection: Equatable {
    case up
    case down
}

enum HandLocation: Equatable {
    case aboveHead
    case atStomach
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
