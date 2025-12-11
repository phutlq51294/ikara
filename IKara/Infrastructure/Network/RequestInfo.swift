//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

/// HTTP header
public typealias HTTPHeader = [String: String]

/// HTTP header value
public enum HTTPHeaderValue: String {
    case applicationJson = "application/json"
    case textHTML = "text/html"
    case textPlain = "text/plain"
}

/// HTTP method
public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

///  HTTP header key
public enum HTTPHeaderKey: String {
    case authorization = "Authorization"
    case contentType = "Content-Type"
    case accept = "Accept"
    case acceptEncoding = "Accept-Encoding"
    case apiVersion = "apiVersion"
    case accessToken = "Access-Token"
    case client = "Client"
    case expiry = "Expiry"
    case uid = "Uid"
    case deviceId = "Device-Id"
    case xNewPopupsCount = "X-NEW-POPUPS-COUNT"
    case xNewBannersCount = "X-NEW-BANNERS-COUNT"
    case xFestivalsCount = "X-FESTIVALS-COUNT"
    case xComadoTerminalToken = "X-Comado-Terminal-Token"
    
    var lowercasedValue: String {
        rawValue.lowercased()
    }
    
    var uppercasedValue: String {
        rawValue.uppercased()
    }
}

/// RequestInfo
public struct RequestInfo {
    let url: URL
    let method: HTTPMethod
    let basicAuth: Bool
    let asJson: Bool
    let headers: HTTPHeader?

    /// Initialization
    /// - Parameters:
    ///   - url: request URL
    ///   - method: request http method
    ///   - headers: request header
    public init(
        url: URL,
        method: HTTPMethod,
        basicAuth: Bool = true,
        asJson: Bool = true,
        customHeader: HTTPHeader? = nil
    ) {
        self.url = url
        self.method = method
        self.basicAuth = basicAuth
        self.asJson = asJson

        var headers: HTTPHeader = [:]
        let contentType: String =
            asJson ? HTTPHeaderValue.applicationJson.rawValue : "application/x-www-form-urlencoded"
        headers[HTTPHeaderKey.contentType.rawValue] = contentType
        
        if let customHeader = customHeader {
            customHeader.forEach { key, value in
                headers[key] = value
            }
        }
        
        self.headers = headers
    }
}
