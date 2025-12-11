import Combine
import Foundation

/// Triển khai repository cho login social dùng Combine + NetworkService
public final class SocialLoginRepositoryImpl: SocialLoginRepository {
    
    @Injected var apiClient: NetworkService
    private let deviceInfo: DeviceInfoProvider
    
    public init(deviceInfo: DeviceInfoProvider = DeviceInfo.shared) {
        self.deviceInfo = deviceInfo
    }
    
    public func loginSocial(
        type: UserModel.ProviderType,
        tokenSocial: TokenSocial?,
        extra: [String: Any]
    ) -> AnyPublisher<NetworkState, NetworkError> {
        guard let tokenSocial else {
            return Fail(error: makeError(message: "Không tìm thấy token social"))
                .eraseToAnyPublisher()
        }
        
        var params = UserRequestModel().toJsonDevice(extra: extra, deviceInfo: deviceInfo)
        mergeTokenInfo(type: type, tokenSocial: tokenSocial, params: &params)
        
        let urlString = endpoint(for: type).path
        let jsonString = try? JsonHelper.encodeJsonStringFromDict(params)
        let encryptedParam = AppEncrypt.encryption(jsonString ?? "")
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        return request.map { data in
            let isSuccess = data.status?.lowercased() == "ok"
            return NetworkState(data: data, isSuccess: isSuccess)
        }
        .eraseToAnyPublisher()
    }
    
    public func logout() -> AnyPublisher<NetworkState, NetworkError> {
        guard let facebookId = UserManager.shared.getCurrentUser()?.facebookId else {
            return Fail(error: makeError(message: "Không tìm thấy facebookId"))
                .eraseToAnyPublisher()
        }
        let extra: [String: Any] = ["facebookId": facebookId]
        let params = UserRequestModel().toJsonDevice(extra: extra, deviceInfo: deviceInfo)
        let urlString = APIEndpoints.disconnectUsingFacebook.path
        return request(urlString: urlString, params: params)
    }
    
    public func getRecentLogin(params: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.getRecentLogin.path
        let jsonString = try? JsonHelper.encodeJsonString(from: params)
        let encryptedParam = AppEncrypt.encryption(jsonString ?? "")
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }
    
    public func confirmConnectRecentUser(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        let urlString = APIEndpoints.confirmConnectRecentUser.path
        
        guard let jsonString = try? JsonHelper.encodeJsonStringFromDict(params) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: "Invalid params"),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let encryptedParam = AppEncrypt.encryption(jsonString)
        
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            ).eraseToAnyPublisher()
        }
        
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        let request = apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        
        return request.eraseToAnyPublisher()
    }
}

private extension SocialLoginRepositoryImpl {
    func request(
        urlString: String,
        params: [String: Any]
    ) -> AnyPublisher<NetworkState, NetworkError> {
        guard let jsonString = try? JsonHelper.encodeJsonStringFromDict(params) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: "Invalid params"),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        
        let encryptedParam = AppEncrypt.encryption(jsonString)
        guard let url = URL(string: urlString) else {
            return Fail(
                error: NetworkError(
                    initialError: .invalidURL(url: urlString),
                    backendError: nil
                )
            )
            .eraseToAnyPublisher()
        }
        
        let requestInfo = RequestInfo(url: url, method: .post, asJson: false, customHeader: nil)
        let body = ParametersBody(parameters: encryptedParam)
        return apiClient.requestAPI(
            info: requestInfo,
            parameters: body,
            decodable: NetworkData.self
        )
        .map { data in
            let isSuccess = data.status?.lowercased() == "ok"
            return NetworkState(data: data, isSuccess: isSuccess)
        }
        .eraseToAnyPublisher()
    }
    
    func endpoint(for social: UserModel.ProviderType) -> APIEndpoints {
        switch social {
        case .google:
            return .connectUsingGoogle
        case .facebook:
            return .connectUsingFacebook
        case .apple:
            return .connectUsingApple
        case .mobile:
            return .connectUsingFirebase
        }
    }
    
    func mergeTokenInfo(
        type: UserModel.ProviderType,
        tokenSocial: TokenSocial,
        params: inout [String: Any]
    ) {
        switch type {
        case .google:
            params["idToken"] = tokenSocial.token
        case .facebook:
            params["accessToken"] = tokenSocial.token
        case .apple:
            params["accessToken"] = tokenSocial.token
            params["facebookId"] = tokenSocial.facebookId
            params["name"] = tokenSocial.name
            params["email"] = tokenSocial.email
        case .mobile:
            params["accessToken"] = tokenSocial.token
            params["facebookId"] = tokenSocial.facebookId
        }
    }
    
    func makeError(message: String) -> NetworkError {
        let backendError = BackendError(
            errorCode: ErrorConnectionCode.other.rawValue,
            errorMessage: message
        )
        return NetworkError(initialError: nil, backendError: backendError)
    }
}
