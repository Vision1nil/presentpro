//
//  GestureClassifierTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics
import Foundation
import Testing
@testable import PresentPro

struct GestureClassifierTests {
    @Test func extendedFingerCountDetectsFive() {
        let hand = makeHandPose(isThumbExtended: true, extendedFingers: [.index, .middle, .ring, .little])
        #expect(GestureRules.extendedFingerCount(for: hand) == 5)
    }

    @Test func thumbDirectionDetectsUp() {
        let hand = makeHandPose(isThumbExtended: true, extendedFingers: [])
        #expect(GestureRules.thumbDirection(for: hand) == .up)
    }

    @Test func fingerCountIgnoresThumbWhenRequested() {
        let hand = makeHandPose(isThumbExtended: true, extendedFingers: [.index])
        #expect(GestureRules.extendedFingerCount(for: hand, includeThumb: false) == 1)
    }

    @Test func framingHintMovesCloserWhenSmall() {
        let body = makeBodyPose(points: [
            .leftShoulder: CGPoint(x: 0.45, y: 0.45),
            .rightShoulder: CGPoint(x: 0.55, y: 0.45),
            .leftHip: CGPoint(x: 0.46, y: 0.55),
            .rightHip: CGPoint(x: 0.54, y: 0.55),
            .neck: CGPoint(x: 0.5, y: 0.4),
            .root: CGPoint(x: 0.5, y: 0.6)
        ])

        #expect(GestureRules.framingHint(for: body) == .moveCloser)
    }

    @Test func movementAnalyzerVarianceIncreases() {
        let analyzer = MovementAnalyzer(windowSize: 5, minSamples: 2)
        let poseA = makeBodyPose(points: [.root: CGPoint(x: 0.2, y: 0.2)])
        let poseB = makeBodyPose(points: [.root: CGPoint(x: 0.8, y: 0.8)])

        _ = analyzer.update(body: poseA)
        let metrics = analyzer.update(body: poseB)
        #expect((metrics?.variance ?? 0) > 0)
    }

    @Test func classifierDebouncesActivation() {
        var now = Date()
        let classifier = GestureClassifier(nowProvider: { now })

        let leftHand = makeHandPose(isThumbExtended: true, extendedFingers: [])
        let rightHand = makeHandPose(isThumbExtended: true, extendedFingers: [])

        classifier.analyze(body: nil, leftHand: leftHand, rightHand: rightHand)
        #expect(!classifier.currentGestures.contains(.thumbsUp))

        now.addTimeInterval(1.1)
        classifier.analyze(body: nil, leftHand: leftHand, rightHand: rightHand)
        #expect(classifier.currentGestures.contains(.thumbsUp))
    }

    @Test func fingerCountPrefersCountWhenFingersExtended() {
        var now = Date()
        let classifier = GestureClassifier(nowProvider: { now })
        let leftHand = makeHandPose(isThumbExtended: true, extendedFingers: [.index, .middle, .ring, .little])

        classifier.analyze(body: nil, leftHand: leftHand, rightHand: nil)
        #expect(!classifier.currentGestures.contains(.fingers5))

        now.addTimeInterval(1.1)
        classifier.analyze(body: nil, leftHand: leftHand, rightHand: nil)
        #expect(classifier.currentGestures.contains(.fingers5))
        #expect(!classifier.currentGestures.contains(.thumbsUp))
    }

    private func makeBodyPose(points: [BodyJoint: CGPoint], confidence: Float = 1.0) -> BodyPose {
        BodyPose(points: points, confidence: confidence)
    }

    private func makeHandPose(isThumbExtended: Bool,
                              extendedFingers: Set<HandFinger>,
                              chirality: HandPose.Chirality = .left) -> HandPose {
        let wrist = CGPoint(x: 0.5, y: 0.8)
        var points: [HandJoint: CGPoint] = [.wrist: wrist]

        let thumbMP = CGPoint(x: 0.42, y: 0.65)
        let thumbIP = CGPoint(x: 0.4, y: 0.52)
        let thumbTip = isThumbExtended ? CGPoint(x: 0.38, y: 0.4) : CGPoint(x: 0.43, y: 0.6)
        points[.thumbMP] = thumbMP
        points[.thumbIP] = thumbIP
        points[.thumbTip] = thumbTip

        addFinger(&points, finger: .index, baseX: 0.46, extended: extendedFingers.contains(.index))
        addFinger(&points, finger: .middle, baseX: 0.5, extended: extendedFingers.contains(.middle))
        addFinger(&points, finger: .ring, baseX: 0.54, extended: extendedFingers.contains(.ring))
        addFinger(&points, finger: .little, baseX: 0.58, extended: extendedFingers.contains(.little))

        return HandPose(points: points, chirality: chirality, confidence: 1.0)
    }

    private func addFinger(_ points: inout [HandJoint: CGPoint],
                           finger: HandFinger,
                           baseX: CGFloat,
                           extended: Bool) {
        let mcp = CGPoint(x: baseX, y: 0.6)
        let tip = extended ? CGPoint(x: baseX, y: 0.35) : CGPoint(x: baseX, y: 0.58)
        switch finger {
        case .index:
            points[.indexMCP] = mcp
            points[.indexTip] = tip
        case .middle:
            points[.middleMCP] = mcp
            points[.middleTip] = tip
        case .ring:
            points[.ringMCP] = mcp
            points[.ringTip] = tip
        case .little:
            points[.littleMCP] = mcp
            points[.littleTip] = tip
        }
    }
}

private enum HandFinger {
    case index
    case middle
    case ring
    case little
}
