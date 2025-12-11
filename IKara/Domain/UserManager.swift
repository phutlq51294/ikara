import Foundation
import UIKit

/// Manager để quản lý thông tin user và gọi API lấy profile
public class UserManager {
	/// Singleton instance của UserManager
	public static let shared = UserManager()
	/// User hiện tại
    public var currentUser: UserModel?
    private var user: UserModel?
    
	/// Ảnh profile hiện tại
	public var profileImage: UIImage?
	private var hasFetchedUserProfile = false
	
	private init() {}
    /// Set User hiện tại
    /// - Parameter user: UserModel cần set
    public func setCurrentUser(_ user: UserModel?) {
        self.user = user
    }
    /// Get User hiện tại
    /// - Returns: UserModel hiện tại hoặc nil
    public func getCurrentUser() -> UserModel? {
        return self.user
    }
	
	/// Lấy thông tin profile của user hiện tại và tự động tải ảnh
	/// - Parameter completion: Callback trả về kết quả (UserModel, UIImage? hoặc Error)
	public func fetchUserProfileWithImage(completion: @escaping (Result<(UserModel, UIImage?), Error>) -> Void) {
		print("[UserManager] Bắt đầu fetchUserProfileWithImage")
	}
	
	/// Hàm first time fetch - kiểm tra và chỉ gọi fetchUserProfileWithImage một lần duy nhất
	public func firstTimeFetch() {
		// Kiểm tra xem đã fetch chưa
		if hasFetchedUserProfile {
			print("[UserManager] firstTimeFetch: Đã fetch trước đó, không làm gì cả")
			return
		}
		
		// Nếu chưa fetch thì gọi fetchUserProfileWithImage
		hasFetchedUserProfile = true
		print("[UserManager] firstTimeFetch: Bắt đầu gọi fetchUserProfileWithImage")
		fetchUserProfileWithImage { result in
			switch result {
			case .success(let (user, image)):
				print("[UserManager] firstTimeFetch: Fetch thành công - \(user.name ?? "")")
			case .failure(let error):
				print("[UserManager] firstTimeFetch: Fetch thất bại - \(error.localizedDescription)")
			}
		}
	}
	
	/// Tải ảnh profile từ URL
	/// - Parameters:
	///   - urlString: URL string của ảnh
	///   - completion: Callback trả về UIImage hoặc nil
	public func loadProfileImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
		print("[UserManager] Bắt đầu tải ảnh từ: \(urlString)")
		
		// Kiểm tra xem urlString có phải là JSON không
		if urlString.hasPrefix("{") {
			// Parse JSON để lấy URL thực tế
			guard let data = urlString.data(using: .utf8),
			let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
			let dataDict = json["data"] as? [String: Any],
			let actualUrlString = dataDict["url"] as? String,
			let url = URL(string: actualUrlString) else {
				print("[UserManager] Không thể parse JSON hoặc lấy URL từ: \(urlString)")
				completion(nil)
				return
			}
			
			print("[UserManager] Đã parse được URL từ JSON: \(actualUrlString)")
			downloadImage(from: url, completion: completion)
		} else {
			// URL thông thường
			guard let url = URL(string: urlString) else { 
				print("[UserManager] URL không hợp lệ: \(urlString)")
				completion(nil)
				return 
			}
			downloadImage(from: url, completion: completion)
		}
	}
	
	/// Download ảnh từ URL
	/// - Parameters:
	///   - url: URL của ảnh
	///   - completion: Callback trả về UIImage hoặc nil
	private func downloadImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
		URLSession.shared.dataTask(with: url) { data, _, error in
			guard let data = data, error == nil else {
				print("[UserManager] Lỗi tải ảnh: \(error?.localizedDescription ?? "Unknown error")")
				DispatchQueue.main.async {
					completion(nil)
				}
				return
			}
			
			DispatchQueue.main.async {
				if let image = UIImage(data: data) {
					print("[UserManager] Đã tải ảnh profile thành công")
					completion(image)
				} else {
					print("[UserManager] Không thể tạo UIImage từ data")
					completion(nil)
				}
			}
		}.resume()
	}
	
	/// Cập nhật thông tin user hiện tại
	/// - Parameter user: UserModel mới
	public func updateCurrentUser(_ user: UserModel) {
		DispatchQueue.main.async {
			self.currentUser = user
			print("[UserManager] Đã cập nhật thông tin user: \(user.name ?? "")")
		}
	}
	
	/// Cập nhật ảnh profile
	/// - Parameter image: UIImage mới
	public func updateProfileImage(_ image: UIImage) {
		DispatchQueue.main.async {
			self.profileImage = image
			print("[UserManager] Đã cập nhật ảnh profile")
		}
	}
	
	/// Đăng xuất - xóa dữ liệu user hiện tại
	public func logout() {
		DispatchQueue.main.async {
			self.currentUser = nil
			self.profileImage = nil
			self.hasFetchedUserProfile = false
			print("[UserManager] Đã đăng xuất và xóa dữ liệu user")
		}
	}
} 
