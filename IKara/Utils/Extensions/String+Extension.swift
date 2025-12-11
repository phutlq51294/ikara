import Foundation

extension String {
    /// Loại bỏ dấu "+" trong facebookId
    /// Ví dụ: "firebase+12912812" -> "firebase12912812"
    var cleanedFacebookId: String {
        return self.replacingOccurrences(of: "+", with: "")
    }
    
    /// Kiểm tra xem string có chứa dấu "+" không
    var containsPlusSign: Bool {
        return self.contains("+")
    }
    
    /// Viết hoa chữ đầu tiên của string
    /// Ví dụ: "điều khoản" -> "Điều khoản"
    func capitalizingFirstLetter() -> String {
        return prefix(1).uppercased() + dropFirst()
    }
} 
