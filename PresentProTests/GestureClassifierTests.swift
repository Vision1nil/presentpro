//
//  GestureClassifierTests.swift
//  PresentProTests
//
//  Created by Harshit Agrawal on 12/31/25.
//

import CoreGraphics
import Testing
@testable import PresentPro

struct GestureClassifierTests {
    @Test func armsCrossedRuleDetects() {
        let body = makeBodyPose(points: [
            .leftWrist: CGPoint(x: 0.45, y: 0.4),
            .rightWrist: CGPoint(x: 0.55, y: 0.4),
            .leftElbow: CGPoint(x: 0.35, y: 0.45),
            .rightElbow: CGPoint(x: 0.65, y: 0.45),
            .leftShoulder: CGPoint(x: 0.3, y: 0.3),
            .rightShoulder: CGPoint(x: 0.7, y: 0.3)
        ])

        #expect(GestureRules.isArmsCrossed(body))
    }

    @Test func openPostureRuleDetects() {
        let body = makeBodyPose(points: [
            .leftWrist: CGPoint(x: 0.1, y: 0.4),
            .rightWrist: CGPoint(x: 0.9, y: 0.4),
            .leftShoulder: CGPoint(x: 0.3, y: 0.3),
            .rightShoulder: CGPoint(x: 0.7, y: 0.3),
            .leftHip: CGPoint(x: 0.35, y: 0.7),
            .rightHip: CGPoint(x: 0.65, y: 0.7)
        ])

        #expect(GestureRules.isOpenPosture(body))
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

        let body = makeBodyPose(points: [
            .leftWrist: CGPoint(x: 0.45, y: 0.4),
            .rightWrist: CGPoint(x: 0.55, y: 0.4),
            .leftElbow: CGPoint(x: 0.35, y: 0.45),
            .rightElbow: CGPoint(x: 0.65, y: 0.45),
            .leftShoulder: CGPoint(x: 0.3, y: 0.3),
            .rightShoulder: CGPoint(x: 0.7, y: 0.3)
        ])

        classifier.analyze(body: body)
        #expect(!classifier.currentGestures.contains(.armsCrossed))

        now.addTimeInterval(1.1)
        classifier.analyze(body: body)
        #expect(classifier.currentGestures.contains(.armsCrossed))
    }

    private func makeBodyPose(points: [BodyJoint: CGPoint], confidence: Float = 1.0) -> BodyPose {
        BodyPose(points: points, confidence: confidence)
    }
}
