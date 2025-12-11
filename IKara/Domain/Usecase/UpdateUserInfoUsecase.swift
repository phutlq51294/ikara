import Foundation

/// Usecase để cập nhật thông tin profile của user
class UpdateUserInfoUsecase {
    private let profileRepository: ProfileRepository
    
    /// Khởi tạo UpdateUserInfoUsecase
    /// - Parameter profileRepository: Repository để gọi API cập nhật profile
    init(profileRepository: ProfileRepository) {
        self.profileRepository = profileRepository
    }
    
    /// Gọi API cập nhật thông tin profile của user
    /// - Parameters:
    ///   - name: Tên hiển thị của user
    ///   - profileImageLink: Link ảnh đại diện
    ///   - gender: Giới tính (male/female)
    ///   - signature: Chữ ký/status (có thể là chuỗi rỗng để xóa status)
    ///   - email: Email
    ///   - firebaseAccessToken: Token Firebase (nếu có)
    ///   - birthday: Ngày sinh (epoch milliseconds)
    ///   - completion: Callback trả về kết quả (Bool hoặc Error)
}
