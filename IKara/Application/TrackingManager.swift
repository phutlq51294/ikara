//
//  TrackingManager.swift
//  IKara
//
//  Created by GPT on 25/11/2025.
//

import AppTrackingTransparency
import AdSupport

@available(iOS 14, *)
final class TrackingManager {
    static let shared = TrackingManager()
    private init() {}

    func requestTrackingIfNeeded(
        completion: ((ATTrackingManager.AuthorizationStatus) -> Void)? = nil
    ) {
        ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.async {
                completion?(status)
            }
        }
    }

    var isAuthorized: Bool {
        if #available(iOS 14, *) {
            return ATTrackingManager.trackingAuthorizationStatus == .authorized
        }
        return true
    }
}
