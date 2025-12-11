//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

class StringExtention {}
extension String {
    /// Email regex
    var regexEmail: Bool {
        if self.count > 50 {
            return false
        }
        let regex = try?
        NSRegularExpression(
            pattern: "^[a-zA-Z0-9_\\+-]+(\\.[a-zA-Z0-9_\\+-]+)*@[a-zA-Z0-9-]+(\\.[a-zA-Z0-9-]+)*\\.([a-zA-Z]{2,6})$",
            options: .caseInsensitive
        )
        return regex?.firstMatch(in: self, options: [], range: NSRange(location: 0, length: count )) != nil
    }
}
