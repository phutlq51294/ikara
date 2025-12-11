import Foundation

/// Model gửi request user lên server, chứa thông tin thiết bị và app
public struct UserRequestModel: Codable {
    /// Nền tảng (IOS)
    public var platform: String?
    /// Ngôn ngữ (vi, en, ...)
    public var language: String?
    /// Tên package/bundle
    public var packageName: String?
    /// Device ID
    public var deviceId: String?
    /// Ngôn ngữ client
    public var clientLanguage: String?
    /// Phiên bản app
    public var version: String?
    /// Thời gian request (epoch ms)
    public var requestTime: Int64?
    /// User ID (cho API cũ)
    public var userId: String?

    /// Khởi tạo UserRequestModel
    public init(
        platform: String? = nil,
        language: String? = nil,
        packageName: String? = nil,
        deviceId: String? = nil,
        clientLanguage: String? = nil,
        version: String? = nil,
        requestTime: Int64? = nil,
        userId: String? = nil
    ) {
        self.platform = platform
        self.language = language
        self.packageName = packageName
        self.deviceId = deviceId
        self.clientLanguage = clientLanguage
        self.version = version
        self.requestTime = requestTime
        self.userId = userId
    }

    /// Build dictionary param gửi lên server, tự động lấy thông tin thiết bị
    /// - Parameters:
    ///   - extra: Thêm các trường ngoài vào param
    ///   - deviceInfo: Provider cung cấp thông tin thiết bị
    /// - Returns: Dictionary param
    public func toJsonDevice(
        extra: [String: Any] = [:],
        deviceInfo: DeviceInfoProvider
    ) -> [String: Any] {
        var map: [String: Any] = [
            "platform": deviceInfo.platform,
            "language": deviceInfo.language,
            "packageName": deviceInfo.packageName,
            "version": deviceInfo.appVersion,
            "requestTime": Int64(Date().timeIntervalSince1970 * 1000),
            "userId": deviceInfo.deviceId,
            "deviceId": deviceInfo.deviceId
        ]
        for (key, value) in extra { map[key] = value }
        return map
    }
}

/// Protocol để inject thông tin thiết bị cho UserRequestModel
public protocol DeviceInfoProvider {
    /// Nền tảng (IOS)
    var platform: String { get }
    /// Ngôn ngữ (vi, en, ...)
    var language: String { get }
    /// Tên package/bundle
    var packageName: String { get }
    /// Phiên bản app
    var appVersion: String { get }
    /// Device ID
    var deviceId: String { get }
    } 
