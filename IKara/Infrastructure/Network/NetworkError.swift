//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Alamofire

/// Network error
public struct NetworkError: Error {
    let initialError: AFError?
    let backendError: BackendError?
}

/// Backend error
public struct BackendError: Codable, Error {
    let errorCode: Int
    let errorMessage: String
}

extension NetworkError {
    var title: String {
        let defaultTitle = Localization.systemErrorTitle.localizedString
        if let afError = initialError {
            let error = ErrorConnectionCode(rawValue: afError.responseCode ?? .zero)
            return error?.getMessageTitle() ?? defaultTitle
        }
        if let backendError = backendError {
            let error = ErrorConnectionCode(rawValue: backendError.errorCode)
            return error?.getMessageTitle() ?? defaultTitle
        }
        return defaultTitle
    }

    var message: String {
        if let afError = initialError {
            switch afError {
            case .sessionTaskFailed:
                return ErrorConnectionCode.decodeFail.getMessage()
            default:
                let error = ErrorConnectionCode(rawValue: afError.responseCode ?? .zero)
                if error == .badRequest {
                    return String(
                        format:
                            error?.getMessage() ?? afError.localizedDescription,
                        afError.localizedDescription
                    )
                }
                return error?.getMessage() ?? afError.localizedDescription
            }
        }
        if let backendError = backendError {
            let error = ErrorConnectionCode(rawValue: backendError.errorCode)
            return error?.getMessage() ?? Localization.otherErrorMessage.localizedString
        }
        return Localization.otherErrorMessage.localizedString
    }

    /// Default error
    static var defaultError: NetworkError {
        NetworkError(initialError: nil, backendError: nil)
    }

    /// Timeout error
    static var timeoutError: NetworkError {
        NetworkError(
            initialError: nil,
            backendError: BackendError(
                errorCode: ErrorConnectionCode.timeOut.rawValue,
                errorMessage: ErrorConnectionCode.timeOut.getMessage()
            )
        )
    }
}

/// Error connection code
public enum ErrorConnectionCode: Int {
    case other = 0
    case badRequest = 400
    case unAuthorized = 401
    case forbidden = 403
    case notFound = 404
    case methodNotAllow = 405
    case conflict = 409
    case internalServer = 500
    case badGateway = 502
    case serviceUnavailable = 503
    case decodeFail = 200
    case timeOut = -1001

    /// Get network error message
    /// - Returns: network error message
    func getMessage() -> String {
        switch self {
        case .badRequest:
            Localization.badRequestMessage.localizedString
        case .unAuthorized:
            Localization.unauthorizedMessage.localizedString
        case .forbidden:
            Localization.forbiddenMessage.localizedString
        case .notFound:
            Localization.contentNotFoundMessage.localizedString
        case .timeOut:
            Localization.timeoutMessage.localizedString
        default:
            Localization.otherErrorMessage.localizedString
        }
    }

    /// Get network error title
    /// - Returns: network error title
    func getMessageTitle() -> String {
        switch self {
        case .badRequest:
            Localization.communicationErrorTitle.localizedString
        case .unAuthorized:
            Localization.unauthorizedTitle.localizedString
        case .forbidden:
            Localization.errorTitle.localizedString
        case .notFound:
            Localization.errorTitle.localizedString
        case .timeOut:
            Localization.errorTitle.localizedString
        default:
            Localization.errorTitle.localizedString
        }
    }
}
