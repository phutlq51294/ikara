import Foundation
import UIKit
import Security

public class DeviceInfo: DeviceInfoProvider {
    public static let shared = DeviceInfo.getDevice()
    
    public let platform: String
    public let language: String
    public let packageName: String
    public let appVersion: String
    public let deviceId: String
    public let deviceName: String?
    public let tempDirectory: String?
    
    private init(
        platform: String,
        language: String,
        packageName: String,
        appVersion: String,
        deviceId: String,
        deviceName: String?,
        tempDirectory: String?
    ) {
        self.platform = platform
        self.language = language
        self.packageName = packageName
        self.appVersion = appVersion
        self.deviceId = deviceId
        self.deviceName = deviceName
        self.tempDirectory = tempDirectory
    }
    
    public static func getDevice() -> DeviceInfo {
        let platform: String = "IOS"
        let language: String = Locale.current.languageCode ?? "vi"
        let packageName: String = Bundle.main.bundleIdentifier ?? ""
        let appVersion: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let deviceId: String = KeychainUtil.getDeviceId()
        let deviceName: String? = UIDevice.current.model
        let tempDirectory: String? = NSTemporaryDirectory()
        return DeviceInfo(
            platform: platform,
            language: language,
            packageName: packageName,
            appVersion: appVersion,
            deviceId: deviceId,
            deviceName: deviceName,
            tempDirectory: tempDirectory
        )
    }
    
    public func toUserRequestModel() -> UserRequestModel {
        .init(
            platform: platform,
            language: language,
            packageName: packageName,
            deviceId: deviceId,
            version: appVersion,
            requestTime: Int64(Date().timeIntervalSince1970 * 1000),
            userId: deviceId
        )
    }
    
    public func toUserRequestMap(extra: [String: Any] = [:]) -> [String: Any] {
        let model = toUserRequestModel()
        return model.toJsonDevice(extra: extra, deviceInfo: self)
    }
}

final class KeychainUtil {
        static let userDefaultsKey = "userID"
        static let keychainKey = "iKaraDeviceId"

        static func getDeviceId() -> String {
            // 1. Ưu tiên lấy từ UserDefaults nếu có (giống code cũ)
            if let fromUserDefaults = UserDefaults.standard.string(forKey: userDefaultsKey), !fromUserDefaults.isEmpty {
                return fromUserDefaults
            }

            // 2. Nếu không có, thử lấy từ Keychain (nếu đã chuyển)
            if let fromKeychain = getFromKeychain(key: keychainKey), !fromKeychain.isEmpty {
                return fromKeychain
            }

            // 3. Tạo mới nếu chưa có (giống với logic cũ)
            var uuid: String?

            // 3.1 Advertising Identifier (IDFA) — không dùng nếu không có quyền
            // => Bỏ qua vì khó dùng sau iOS 14.5+

            // 3.2 identifierForVendor
            uuid = UIDevice.current.identifierForVendor?.uuidString.uppercased()

            // 3.3 Fallback nếu không có UUID
            if uuid == nil {
                uuid = UUID().uuidString.uppercased()
            }

            // 3.4 Nếu UUID all-zero thì dùng globallyUniqueString
            if uuid == "00000000-0000-0000-0000-000000000000" {
                uuid = ProcessInfo.processInfo.globallyUniqueString
            }

            // 4. Sinh số 5 chữ số từ device name
            let nameHash = abs(UIDevice.current.name.hash % 90_000 + 10_000)
            let numberPart = String(nameHash)

            // 5. Tạo HEX 16 ký tự từ timestamp lần đầu chạy
            let timestamp = UInt64(Date().timeIntervalSince1970 * 1000)
            let hexPart = String(format: "%016llX", timestamp)

            // 6. Kết hợp thành Device ID
            let finalId = "\(uuid!)-\(numberPart)-\(hexPart)"

            // 7. Lưu vào cả UserDefaults và Keychain
            UserDefaults.standard.setValue(finalId, forKey: userDefaultsKey)
            saveToKeychain(value: finalId, key: keychainKey)

            return finalId
        }

        // MARK: - Keychain helper
        static func saveToKeychain(value: String, key: String) {
            guard let data = value.data(using: .utf8) else { return }

            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrAccount as String: key,
                kSecValueData as String: data
            ]
            SecItemDelete(query as CFDictionary)
            SecItemAdd(query as CFDictionary, nil)
        }

        static func getFromKeychain(key: String) -> String? {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrAccount as String: key,
                kSecReturnData as String: true,
                kSecMatchLimit as String: kSecMatchLimitOne
            ]
            var result: AnyObject?
            if SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
               let data = result as? Data {
                return String(data: data, encoding: .utf8)
            }
            return nil
        }
}
