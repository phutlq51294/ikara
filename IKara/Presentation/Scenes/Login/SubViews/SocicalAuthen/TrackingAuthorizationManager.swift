import Foundation
import AppTrackingTransparency
import AdSupport

final class TrackingAuthorizationManager {
    
    enum TrackingStatus {
        case authorized
        case denied
        case restricted
        case notDetermined
        case unavailable // Dưới iOS 14
    }

    /// Kiểm tra và xin quyền theo dõi từ người dùng.
    /// - Parameter completion: Gọi callback với trạng thái `TrackingStatus`.
    static func requestAuthorization(completion: @escaping (TrackingStatus) -> Void) {
        guard #available(iOS 14, *) else {
            print("[ATT] iOS < 14: Không hỗ trợ ATT.")
            completion(.unavailable)
            return
        }

        ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized:
                    print("[ATT] ✅ Đã được cấp quyền theo dõi.")
                    completion(.authorized)
                case .denied:
                    print("[ATT] ❌ Người dùng đã từ chối theo dõi.")
                    completion(.denied)
                case .restricted:
                    print("[ATT] ⚠️ Bị giới hạn theo dõi bởi hệ thống.")
                    completion(.restricted)
                case .notDetermined:
                    print("[ATT] 🤔 Chưa được yêu cầu.")
                    completion(.notDetermined)
                @unknown default:
                    print("[ATT] ❓ Trạng thái không xác định.")
                    completion(.unavailable)
                }
            }
        }
    }

    /// Lấy IDFA nếu được cấp quyền (iOS 14+)
    static func advertisingID() -> UUID? {
        guard ASIdentifierManager.shared().isAdvertisingTrackingEnabled else {
            return nil
        }
        return ASIdentifierManager.shared().advertisingIdentifier
    }
}
