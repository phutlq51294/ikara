import Foundation
import UIKit

extension FileManager {
    
    static func generateFileName() -> String {
        let uuid = UUID().uuidString
        return "\(uuid).jpg"
    }
    
    /// Lấy đường dẫn đến documents directory
    static var documentsDirectory: URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    /// Lưu ảnh vào documents directory và trả về filepath
    static func saveImageToDocuments(_ image: UIImage, fileName: String) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("Không thể chuyển đổi ảnh thành data")
            return nil
        }
        
        let documentsPath = documentsDirectory
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        do {
            try imageData.write(to: fileURL)
            print("Đã lưu ảnh thành công tại: \(fileURL.path)")
            return fileURL.path
        } catch {
            print("Lỗi khi lưu ảnh: \(error)")
            return nil
        }
    }
    
    /// Tạo tên file duy nhất cho ảnh avatar
    static func generateAvatarFileName() -> String {
        let timestamp = Int(Date().timeIntervalSince1970 * 1000)
        return "avatar_\(timestamp).jpg"
    }
    
    /// Kiểm tra file có tồn tại không
    static func fileExists(at path: String) -> Bool {
        return FileManager.default.fileExists(atPath: path)
    }
    
    /// Xóa file theo đường dẫn
    static func deleteFile(at path: String) -> Bool {
        do {
            try FileManager.default.removeItem(atPath: path)
            print("Đã xóa file thành công: \(path)")
            return true
        } catch {
            print("Lỗi khi xóa file: \(error)")
            return false
        }
    }
    
    /// Lấy ảnh từ filepath
    static func loadImageFromPath(_ path: String) -> UIImage? {
        guard fileExists(at: path) else {
            print("File không tồn tại: \(path)")
            return nil
        }
        
        return UIImage(contentsOfFile: path)
    }
} 
