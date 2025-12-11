//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

extension Int {
    // MARK: - Constant value
    /// One
    static let one = 1
    /// Two
    static let two = 2
    /// Increase the value by one
    var addOne: Int {
        self + 1
    }
    /// Reduce the value by one
    var minusOne: Int {
        self - 1
    }

    /// Convert seconds to time string
    /// - Returns: Description time string
    func toTimeString() -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.second, .minute, .hour]
        formatter.zeroFormattingBehavior = .pad
        let output = formatter.string(from: TimeInterval(self))!
        let sliceString = output.suffix(from: output.range(of: ":")!.upperBound)
        return self < 3600 ? String(sliceString) : output
    }
}
