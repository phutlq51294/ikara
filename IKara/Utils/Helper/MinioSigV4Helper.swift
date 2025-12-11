//
//  MinioSigV4Helper.swift
//  IKara
//
//  Created by MTDU on 30/6/25.
//

import Foundation
import CryptoKit

struct CanonicalComponents {
    let canonicalURI: String
    let canonicalHeaders: String
    let signedHeaders: String
}

struct StringToSignComponents {
    let credentialScope: String
    let stringToSign: String
}
struct UploadConfig {
    let key: String
    let bucket: String
    let contentType: String
    let endpoint: String
    let region: String
    let accessKey: String
    let secretKey: String
    
    /// Creates an upload configuration for image uploads
    static func uploadImage() -> UploadConfig {
        let endpoint = ConfigKey.endPointUpload.value
        let region = ConfigKey.region.value
        let accessKey = ConfigKey.accessKey.value
        let secretKey = ConfigKey.secretKey.value
        
        return UploadConfig(
            key: "",
            bucket: "ikara-data",
            contentType: "image/jpeg",
            endpoint: endpoint,
            region: region,
            accessKey: accessKey,
            secretKey: secretKey
        )
    }
}

enum MinioSigV4Helper {
    static func signedUploadRequest(data: Data, key: String, config: UploadConfig) -> URLRequest {
        let service = "s3"
        let host = "\(config.endpoint)"
        let method = "PUT"
        let contentType = config.contentType
        let bucket = config.bucket
        let region = config.region
        let accessKey = config.accessKey
        let secretKey = config.secretKey
        
        let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? key
        let url = URL(string: "https://\(host)/\(bucket)/\(encodedKey)")!

        let (amzDate, dateStamp) = getFormattedDate()
        let canonicalComponents = buildCanonicalComponents(
            host: host, 
            bucket: bucket, 
            key: key, 
            amzDate: amzDate
        )
        let hashedCanonicalRequest = buildCanonicalRequest(
            method: method,
            canonicalURI: canonicalComponents.canonicalURI,
            canonicalHeaders: canonicalComponents.canonicalHeaders,
            signedHeaders: canonicalComponents.signedHeaders
        )
        let stringToSignComponents = buildStringToSign(
            amzDate: amzDate,
            dateStamp: dateStamp,
            region: region,
            service: service,
            hashedCanonicalRequest: hashedCanonicalRequest
        )
        let signature = calculateSignature(
            stringToSign: stringToSignComponents.stringToSign,
            secretKey: secretKey,
            dateStamp: dateStamp,
            region: region,
            service: service
        )
        let authorizationHeader = buildAuthorizationHeader(
            accessKey: accessKey,
            credentialScope: stringToSignComponents.credentialScope,
            signedHeaders: canonicalComponents.signedHeaders,
            signature: signature
        )

        return buildURLRequest(
            url: url,
            method: method,
            contentType: contentType,
            amzDate: amzDate,
            authorizationHeader: authorizationHeader
        )
    }

    private static func getFormattedDate() -> (amzDate: String, dateStamp: String) {
        let date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let amzDate = formatter.string(from: date)
        let dateStamp = String(amzDate.prefix(8))
        return (amzDate, dateStamp)
    }

    private static func buildCanonicalComponents(
        host: String, 
        bucket: String, 
        key: String, 
        amzDate: String
    ) -> CanonicalComponents {
        let canonicalURI = "/\(bucket)/\(key)"
        let canonicalHeaders = "host:\(host)\n" + "x-amz-content-sha256:UNSIGNED-PAYLOAD\n" + "x-amz-date:\(amzDate)\n"
        let signedHeaders = "host;x-amz-content-sha256;x-amz-date"
        return CanonicalComponents(
            canonicalURI: canonicalURI,
            canonicalHeaders: canonicalHeaders,
            signedHeaders: signedHeaders
        )
    }

    private static func buildCanonicalRequest(
        method: String,
        canonicalURI: String,
        canonicalHeaders: String,
        signedHeaders: String
    ) -> String {
        let canonicalRequest = [
            method,
            canonicalURI,
            "",
            canonicalHeaders,
            signedHeaders,
            "UNSIGNED-PAYLOAD"
        ].joined(separator: "\n")
        return SHA256.hash(data: Data(canonicalRequest.utf8)).hexString
    }

    private static func buildStringToSign(
        amzDate: String,
        dateStamp: String,
        region: String,
        service: String,
        hashedCanonicalRequest: String
    ) -> StringToSignComponents {
        let credentialScope = "\(dateStamp)/\(region)/\(service)/aws4_request"
        let stringToSign = """
        AWS4-HMAC-SHA256
        \(amzDate)
        \(credentialScope)
        \(hashedCanonicalRequest)
        """
        return StringToSignComponents(
            credentialScope: credentialScope,
            stringToSign: stringToSign
        )
    }

    private static func calculateSignature(
        stringToSign: String,
        secretKey: String,
        dateStamp: String,
        region: String,
        service: String
    ) -> String {
        let signingKey = getSignatureKey(
            secretKey: secretKey, 
            dateStamp: dateStamp, 
            regionName: region, 
            serviceName: service
        )
        return HMAC<SHA256>.authenticationCode(
            for: Data(stringToSign.utf8), 
            using: SymmetricKey(data: signingKey)
        ).hexString
    }

    private static func buildAuthorizationHeader(
        accessKey: String,
        credentialScope: String,
        signedHeaders: String,
        signature: String
    ) -> String {
        return """
        AWS4-HMAC-SHA256 Credential=\(accessKey)/\(credentialScope), SignedHeaders=\(signedHeaders), Signature=\(signature)
        """
    }

    private static func buildURLRequest(
        url: URL,
        method: String,
        contentType: String,
        amzDate: String,
        authorizationHeader: String
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(contentType, forHTTPHeaderField: "Content-Type")
        request.setValue(amzDate, forHTTPHeaderField: "x-amz-date")
        request.setValue("UNSIGNED-PAYLOAD", forHTTPHeaderField: "x-amz-content-sha256")
        request.setValue(authorizationHeader, forHTTPHeaderField: "Authorization")
        return request
    }

    static func getSignatureKey(secretKey: String, dateStamp: String, regionName: String, serviceName: String) -> Data {
        let kDate = hmacSHA256(key: "AWS4\(secretKey)", data: dateStamp)
        let kRegion = hmacSHA256(key: kDate, data: regionName)
        let kService = hmacSHA256(key: kRegion, data: serviceName)
        let kSigning = hmacSHA256(key: kService, data: "aws4_request")
        return kSigning
    }

    static func hmacSHA256(key: String, data: String) -> Data {
        let keyData = Data(key.utf8)
        let symmetricKey = SymmetricKey(data: keyData)
        let dataToSign = Data(data.utf8)
        let hmac = HMAC<SHA256>.authenticationCode(for: dataToSign, using: symmetricKey)
        return Data(hmac)
    }

    static func hmacSHA256(key: Data, data: String) -> Data {
        let symmetricKey = SymmetricKey(data: key)
        let dataToSign = Data(data.utf8)
        let hmac = HMAC<SHA256>.authenticationCode(for: dataToSign, using: symmetricKey)
        return Data(hmac)
    }
}

extension SHA256.Digest {
    var hexString: String {
        self.map { String(format: "%02x", $0) }.joined()
    }
}

extension HashedAuthenticationCode {
    var hexString: String {
        self.map { String(format: "%02x", $0) }.joined()
    }
    
    var data: Data {
        Data(self)
    }
}
