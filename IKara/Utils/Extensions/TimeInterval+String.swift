//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

extension TimeInterval {
    /// Time Interval to Minutes String
    /// - Returns: String
    func toMinutesString() -> String {
        let time = NSInteger(self)
        let minutes = (time / 60) % 60
        return String(format: "%d", minutes)
    }

    /// Time from int to string
    /// - Returns: String
    func toString() -> String {
        let time = NSInteger(self)
        return String(format: "%d", time)
    }

    /// To Milliseconds
    private var milliseconds: Int {
        Int((truncatingRemainder(dividingBy: 1)) * 1000)
    }

    /// To seconds
    private var seconds: Int {
        Int(self) % 60
    }

    /// To minutes
    private var minutes: Int {
        (Int(self) / 60 ) % 60
    }

    /// Hours
    private var hours: Int {
        Int(self) / 3600
    }

    /// String From Time Interval
    /// - Returns: String
    func stringFromTimeInterval() -> String {
        if self.isNaN || self.isInfinite {
            return .empty
        }
        if hours != .zero {
            if hours < 10 {
                return String(format: "%0.1d:%0.2d:%0.2d", hours, minutes, seconds)
            } else if hours >= 10 {
                return String(format: "%0.2d:%0.2d:%0.2d", hours, minutes, seconds)
            }
            return .empty
        } else if minutes != .zero {
            return String(format: "%0.1d:%0.2d", minutes, seconds)
        } else {
            return String(format: "0:%0.2d", seconds)
        }
    }

    /// get GA4 Lesson Length(HH:MM:SS) from lesson time (minutes)
    /// - Parameter style: UnitsStyle
    /// - Returns: String time HH:MM:SS
    func getGA4LessonLength(style: DateComponentsFormatter.UnitsStyle = .positional) -> String {
        let secondTime = TimeInterval(self * 60.0) // minutes -> second
        let dateComponentsFormatter = DateComponentsFormatter()
        dateComponentsFormatter.zeroFormattingBehavior = .pad
        dateComponentsFormatter.allowedUnits = [.hour, .minute, .second]
        return dateComponentsFormatter.string(from: secondTime) ?? .empty
    }
}
