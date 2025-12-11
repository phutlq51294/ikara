import Combine
import Foundation

/// Repository cho login social, thực hiện gọi API qua Combine
public protocol SocialLoginRepository {
    /// Kết nối social media, build param và gọi API
    /// - Parameters:
    ///   - type: Loại social (google, facebook, apple, mobile)
    ///   - tokenSocial: Token và thông tin social đã xác thực
    ///   - extra: Tham số bổ sung
    func loginSocial(
        type: UserModel.ProviderType,
        tokenSocial: TokenSocial?,
        extra: [String: Any]
    ) -> AnyPublisher<NetworkState, NetworkError>
    
    /// Đăng xuất khỏi hệ thống
    func logout(
    ) -> AnyPublisher<NetworkState, NetworkError>
    
    /// Đăng nhập gần đây
    func getRecentLogin(params: UserRequestModel) -> AnyPublisher<NetworkData, NetworkError>
    
    /// confirm đăng nhập gần đây
    func confirmConnectRecentUser(params: [String: Any]) -> AnyPublisher<NetworkData, NetworkError>
}
