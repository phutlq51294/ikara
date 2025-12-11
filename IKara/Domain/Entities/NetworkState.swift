import Foundation

/// Trạng thái trả về từ server cho các API
public struct NetworkState {
    /// Dữ liệu chi tiết trả về từ server
    public var data: NetworkData?
    /// Trạng thái thành công hay thất bại
    public var isSuccess: Bool
    /// Khởi tạo NetworkState
    /// - Parameters:
    ///   - data: Dữ liệu chi tiết trả về từ server
    ///   - isSuccess: Trạng thái thành công hay thất bại
    public init(data: NetworkData? = nil, isSuccess: Bool = false) {
        self.data = data
        self.isSuccess = isSuccess
    }
}

/// Dữ liệu chi tiết trả về từ server
public struct NetworkData: Codable {
    /// Trạng thái trả về (ok, failed, ...)
    public var status: String?
    /// Thông báo trả về từ server
    public var message: String?
    /// Khởi tạo NetworkData
    /// - Parameters:
    ///   - status: Trạng thái trả về
    ///   - message: Thông báo trả về
    public var user: UserModel?
    public var relatedUsers: [UserModel]?
    public var users: [UserModel]?
    public var setDefaultUser: Bool?

    public init(
        status: String? = nil,
        message: String? = nil,
        user: UserModel? = nil,
        relatedUsers: [UserModel]? = nil,
        users: [UserModel]? = nil,
        setDefaultUser: Bool? = nil
    ) {
        self.status = status
        self.message = message
        self.user = user
        self.users = users
        self.relatedUsers = relatedUsers
        self.setDefaultUser = setDefaultUser
    }
}
