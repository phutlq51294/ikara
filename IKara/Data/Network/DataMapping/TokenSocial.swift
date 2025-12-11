//
//  TokenSocial.swift
//  IKara
//
//  Created by MTDU on 28/5/25.
//

import Foundation

/// Model lưu thông tin token social trả về từ các dịch vụ xác thực (Google, Facebook, Apple, ...)
public struct TokenSocial: Codable {
    private enum CodingKeys: String, CodingKey {
        case social
        case token
        case codeVerifier
        case name
        case email
        case facebookId
    }
    /// Loại social (google, facebook, apple...)
    public let social: String?
    /// Token trả về từ social
    public let token: String?
    /// Code verifier (nếu có, ví dụ Zalo)
    public let codeVerifier: String?
    /// Tên user
    public let name: String?
    /// Email user
    public let email: String?
    /// FacebookId hoặc userId social
    public let facebookId: String?
    public init(
        social: String? = nil,
        token: String? = nil,
        codeVerifier: String? = nil,
        name: String? = nil,
        email: String? = nil,
        facebookId: String? = nil
    ) {
        self.social = social
        self.token = token
        self.codeVerifier = codeVerifier
        self.name = name
        self.email = email
        self.facebookId = facebookId
    }
}

/// Tiện ích chuyển TokenSocial thành dictionary để merge vào param gửi lên server
public extension TokenSocial {
    /// Chuyển TokenSocial thành dictionary
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let token = token { dict["accessToken"] = token }
        if let codeVerifier = codeVerifier { dict["verifierCode"] = codeVerifier }
        if let name = name { dict["name"] = name }
        if let email = email { dict["email"] = email }
        if let facebookId = facebookId { dict["facebookId"] = facebookId }
        return dict
    }
}
