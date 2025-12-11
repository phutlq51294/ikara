import Foundation
import CryptoKit

/// Tiện ích mã hoá và tạo signature cho API, giống Flutter
public class AppEncrypt {
    /// Mã hoá param: base64 + nối key giống Flutter
    /// - Parameter dataInString: Chuỗi JSON param
    /// - Returns: Chuỗi mã hoá
    public static func encryption(_ dataInString: String) -> String {
        let base64String = Data(dataInString.utf8).base64EncodedString()
        let encrypt = base64String + "-" + newGetKey(base64String, password: 7_123_358_024, password2: 3564)
        return encrypt
    }
    /// Sinh key từ base64 string và 2 số, giống Flutter
    /// - Parameters:
    ///   - data: Chuỗi base64
    ///   - password: Số thứ nhất
    ///   - password2: Số thứ hai
    /// - Returns: Chuỗi key
    public static func newGetKey(_ data: String, password: Int, password2: Int) -> String {
        var listOfNumbers = String(password2)
        for char in data where char.isNumber {
            listOfNumbers.insert(char, at: listOfNumbers.startIndex)
        }
        let originalKey: String
        if listOfNumbers.count > 15 {
            originalKey = String(listOfNumbers.prefix(15))
        } else {
            originalKey = listOfNumbers
        }
        if let keyInt = Int(originalKey) {
            return String(keyInt + password)
        } else {
            return originalKey
        }
    }
    /// Mã hoá base64 đơn giản
    /// - Parameter dataInString: Chuỗi JSON param
    /// - Returns: Chuỗi base64
    public static func simpleEncryption(_ dataInString: String) -> String {
        return Data(dataInString.utf8).base64EncodedString()
    }
    /// Mã hoá param kiểu cũ (base64 + key khác)
    /// - Parameter dataInString: Chuỗi JSON param
    /// - Returns: Chuỗi mã hoá
    public static func encryptionOld(_ dataInString: String) -> String {
        let base64String = Data(dataInString.utf8).base64EncodedString()
        let encrypt = base64String + "-" + newGetKey(base64String, password: 142_363, password2: 3564)
        return encrypt
    }
    /// Tạo signature SHA256 từ chuỗi jsonBody và secretKey
    /// - Parameters:
    ///   - jsonBody: Chuỗi JSON
    ///   - secretKey: Chuỗi key bí mật
    /// - Returns: Chuỗi signature base64
    public static func generateSignature(_ jsonBody: String, secretKey: String) -> String {
        let key = SymmetricKey(data: Data(secretKey.utf8))
        let signature = HMAC<SHA256>.authenticationCode(for: Data(jsonBody.utf8), using: key)
        return Data(signature).base64EncodedString()
    }
} 
