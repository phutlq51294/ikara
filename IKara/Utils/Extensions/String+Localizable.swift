//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

class StringLocalizable {}
extension String {
    var localizedString: String {
        self.localized()
    }
    
    func localized(comment: String = "") -> String {
        return NSLocalizedString(self, comment: comment)
    }

    /// String empty
    public static var empty: String {
        ""
    }

    /// convert string to date with format
    /// - Parameter format: format
    /// - Returns: a date
    public func toDate(with format: String = "yyyy-MM-dd HH:mm:ss") -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar.current
        dateFormatter.locale = Locale(identifier: "vi_VN")
        dateFormatter.dateFormat = format
        let date = dateFormatter.date(from: self) ?? Date()
        return date
    }

    /// Convert String To Time Interval
    /// - Returns: TimeInterval
    func convertToTimeInterval() -> TimeInterval {
        guard !isEmpty else {
            return .zero
        }
        var interval: Double = .zero

        let parts = components(separatedBy: ":")
        for (index, part) in parts.reversed().enumerated() {
            interval += (Double(part) ?? .zero) * pow(Double(60), Double(index))
        }
        return interval
    }

    /// utf8 Decoded String
    /// - Returns: String
    func utf8DecodedString() -> String {
        let data = self.data(using: .utf8)
        let dataDecoded = String(data: data!, encoding: .nonLossyASCII) ?? ""
        return dataDecoded
    }

    /// utf8 Encoded String
    /// - Returns: String
    func utf8EncodedString() -> String {
        let data = self.data(using: .nonLossyASCII)
        let dataEndcoded = String(data: data!, encoding: .utf8) ?? ""
        return dataEndcoded
    }
}
