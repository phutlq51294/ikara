//
//  LogEvent.swift
//  IKara
//
//  Created by Phien on 2/12/25.
//

import Foundation
import FirebaseAnalytics

// log event lên firebase
struct LogEvent {
   static var screenView: String = "screen_view"
    
    // logEvent
    static func logEvent(nameEvent: String, parameters: [String: Any]? = nil) {
        Analytics.logEvent(nameEvent, parameters: parameters)
    }
}
