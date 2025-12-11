//
//  ConfigKey.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import Foundation

public enum ConfigKey: String {
    case gaeURL = "GAE_URL"
    case baseURL = "BASE_URL"
    case bundleId = "CFBundleIdentifier"
    case appVersion = "CFBundleShortVersionString"
    case appBuild = "CFBundleVersion"
    case endPointUpload = "END_POINT_UPLOAD"
    case region = "REGION"
    case accessKey = "ACCESS_KEY"
    case secretKey = "SECRET_KEY"
    case productName = "PRODUCT_NAME"
    
    public var value: String {
        return (Bundle.main.infoDictionary?[self.rawValue] as? String)?.replacingOccurrences(of: "\\", with: "") ?? ""
    }
}
