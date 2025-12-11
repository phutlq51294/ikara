//
//  JsonHelper.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Foundation

enum JsonHelper {
    static func decode<T: Decodable>(
        _ type: T.Type,
        from filename: String,
        fileExtension: String = "json"
    ) throws -> T? {
        guard let url = Bundle.main.url(forResource: filename, withExtension: fileExtension) else {
            return nil
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    }
    
    static func encode<T: Encodable>(_ value: T) throws -> Data {
        try JSONEncoder().encode(value)
    }
    
    static func jsonObject<T: Encodable>(from value: T) throws -> Any {
        let data = try encode(value)
        return try JSONSerialization.jsonObject(with: data)
    }
    
    static func decodeFromFirebaseSnapshot<T: Decodable>(_ value: Any) throws -> T {
        let data = try JSONSerialization.data(withJSONObject: value)
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    static func encodeJsonString<T: Encodable>(from value: T) throws -> String {
        let data = try encode(value)
        guard let string = String(data: data, encoding: .utf8) else {
            return ""
        }
        return string
    }
    
    static func loadJSONObject(
        from filename: String,
        withExtension ext: String = "json"
    ) throws -> Any {
        guard let url = Bundle.main.url(forResource: filename, withExtension: ext) else {
            return [:]
        }

        let data = try Data(contentsOf: url)
        return try JSONSerialization.jsonObject(with: data, options: [])
    }
    
    static func decodeToJSONObject<T: Decodable & Encodable>(
        type: T.Type,
        from filename: String,
        fileExtension: String = "json"
    ) throws -> Any {
        guard let object = try decode(type, from: filename, fileExtension: fileExtension) else {
            return [:]
        }
        return try jsonObject(from: object)
    }
    
    static func encodeJsonStringFromDict(_ dict: [String: Any]) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: dict, options: [])
        guard let string = String(data: data, encoding: .utf8) else {
            throw NSError(domain: "JsonHelper", code: -1, userInfo:
                            [NSLocalizedDescriptionKey: "Cannot convert data to string"])
        }
        return string
    }
}
