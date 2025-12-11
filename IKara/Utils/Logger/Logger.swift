//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

/// Logger class
final class Logger {
    static var contents = "Fitness"
    static var isLogEnable: Bool {
    #if DEBUG
        return true
    #else
        return true
    #endif
    }
}

extension Logger {
    class func debug(message: @autoclosure () -> Any) {
        guard isLogEnable else { return }
        NSLog("[DEBUG] \(message())")
    }

    class func info(message: @autoclosure () -> Any) {
        guard isLogEnable else { return }
        NSLog("[INFO] \(message())")
    }

    class func error(message: @autoclosure () -> Any) {
        guard isLogEnable else { return }
        NSLog("[ERROR] \(message())")
    }
}
