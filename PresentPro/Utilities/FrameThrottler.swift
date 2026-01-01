//
//  FrameThrottler.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 12/31/25.
//

import Foundation

struct FrameThrottler {
    var minimumInterval: Double
    private(set) var lastTimestampSeconds: Double?

    init(minimumInterval: Double) {
        self.minimumInterval = minimumInterval
        self.lastTimestampSeconds = nil
    }

    mutating func shouldProcessFrame(now: Double = ProcessInfo.processInfo.systemUptime) -> Bool {
        guard let last = lastTimestampSeconds else {
            lastTimestampSeconds = now
            return true
        }

        guard (now - last) >= minimumInterval else {
            return false
        }

        lastTimestampSeconds = now
        return true
    }
}
