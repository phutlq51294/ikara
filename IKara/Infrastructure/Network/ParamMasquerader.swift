//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Alamofire
import Foundation

/// Param Masquerader
public class ParamMasquerader {
    /// Alamofire's HTTP header log mask processing
    public static func maskHeaderLogString(parameters: Alamofire.HTTPHeaders) -> String {
        let targetKeys = ["token", "authorization"] // lower chars
        var retHeaders = Alamofire.HTTPHeaders()
        parameters.forEach { elem in
            retHeaders.add(name: elem.name, value: elem.value)
            let lowerKey = elem.name.lowercased()
            targetKeys.forEach { keyTarget in
                if lowerKey.contains(keyTarget) {
                    retHeaders.add(name: elem.name, value: "*****")
                }
            }
        }
        return retHeaders.description
    }
    
    /// JSON's log mask processing.
    public static func maskJsonParameterLogString<Parameters: Encodable>(_ parameters: Parameters) -> String {
        let targetKeys = ["firstname", "lastname", "customernumber", "telephonenumber", "memberid"] // lower chars
        let uncoverted = "----un converted to logs----"
        do {
            let jsonDict = try parameters.toDictionary(JSONEncoder())
            var retParams = [String: Any]()
            jsonDict.forEach { elem in
                retParams[elem.key] = elem.value
                let lowerKey = elem.key.lowercased()
                targetKeys.forEach { keyTarget in
                    if lowerKey.contains(keyTarget) {
                        retParams[elem.key] = "*****"
                    }
                }
            }
            let jsonData = try JSONSerialization.data(withJSONObject: retParams, options: .prettyPrinted)
            guard let convertedString = String(data: jsonData, encoding: .utf8) else { return uncoverted }
            return convertedString
        } catch {
            return uncoverted
        }
    }
}

extension Encodable {
    /// Converting object to postable dictionary
    func toDictionary(_ encoder: JSONEncoder = JSONEncoder()) throws -> [String: Any] {
        let data = try encoder.encode(self)
        let object = try JSONSerialization.jsonObject(with: data)
        guard let json = object as? [String: Any] else {
            let context = DecodingError.Context(codingPath: [], debugDescription: "Deserialized object")
            throw DecodingError.typeMismatch(type(of: object), context)
        }
        return json
    }
}
