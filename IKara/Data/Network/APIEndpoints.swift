//
//  APIEndpoints.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation

enum APIEndpoints: String {
    case examples = "/examples"
    case connectUsingApple = "/v28.ConnectUsingAppleId"
    case connectUsingFacebook = "/v29.ConnectUsingFacebook"
    case disconnectUsingFacebook = "/v22.DisconnectUsingFacebook"
    case connectUsingGoogle = "/v27.ConnectUsingGoogle"
    case connectUsingFirebase = "/v29.ConnectUsingFirebaseAuthen"
    case getMyProfile = "/v44.GetMyProfile"
    case updateUserInfo = "/v31.UpdateAccountInfo"
    case updateUserInfoMobile = "/v28.UpdateAccountKitInfo"
    case deleteAccount = "/v36.DeleteAccount"
    case getRecentLogin = "/v35.GetLoggedUsers"
    case confirmConnectRecentUser = "/v27.ConfirmConnectRecentUser"
    
    var path: String {
        return ConfigKey.baseURL.value + self.rawValue
    }
}
