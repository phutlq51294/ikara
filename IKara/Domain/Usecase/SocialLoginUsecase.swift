import Combine
import Foundation

/// Các loại social login hỗ trợ
public enum SocialType {
    /// Đăng nhập bằng Google
    case google
    /// Đăng nhập bằng Facebook
    case facebook
    /// Đăng nhập bằng Zalo
    case zalo
    /// Đăng nhập bằng Apple
    case apple
}

/// Usecase mô tả nghiệp vụ social login
public protocol SocialLoginUsecase {
    /// Đăng nhập social, kết hợp token và thông tin thiết bị để tạo param gửi lên server
    /// - Parameters:
    ///   - type: Loại social (google, facebook, zalo, apple)
    ///   - tokenSocial: Token và thông tin social đã xác thực
    ///   - extra: Thêm các trường ngoài vào param nếu cần
    func loginSocial(
        type: UserModel.ProviderType,
        tokenSocial: TokenSocial?
    ) -> AnyPublisher<NetworkState, NetworkError>
    
    /// Đăng xuất khỏi hệ thống
    func logout() -> AnyPublisher<NetworkState, NetworkError>
    
    /// lấy danh sách tài khoản gần đây
    func getRecentLogin(params: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    /// đăng nhập bằng tài khoản gần đây
    func confirmConnectRecentUser(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
}

/// Triển khai SocialLoginUsecase
public struct SocialLoginUsecaseImpl: SocialLoginUsecase {
    @Injected private var repository: SocialLoginRepository
    
    public func loginSocial(
        type: UserModel.ProviderType,
        tokenSocial: TokenSocial?
    ) -> AnyPublisher<NetworkState, NetworkError> {
        repository.loginSocial(
            type: type,
            tokenSocial: tokenSocial,
            extra: [:]
        )
    }
    
    public func logout() -> AnyPublisher<NetworkState, NetworkError> {
        repository.logout()
    }
    
    public func getRecentLogin(params: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError> {
        repository.getRecentLogin(params: params)
    }
    
    public func confirmConnectRecentUser(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError> {
        repository.confirmConnectRecentUser(params: params)
    }
}
