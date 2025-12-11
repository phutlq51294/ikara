struct Setting: Codable {
    let publishInfo: PublishInfo?
    let version: Version?
    let status: Bool
    
    enum CodingKeys: String, CodingKey {
        case publishInfo
        case version
        case status
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        publishInfo = try container.decodeIfPresent(PublishInfo.self, forKey: .publishInfo)
        version = try container.decodeIfPresent(Version.self, forKey: .version)
        status = try container.decodeIfPresent(Bool.self, forKey: .status) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(publishInfo, forKey: .publishInfo)
        try container.encodeIfPresent(version, forKey: .version)
        try container.encode(status, forKey: .status)
    }
}

struct PublishInfo: Codable {
    let date: String?
    let isV1Published: Bool?
    let message: String?
}

struct Version: Codable {
    let currentVersion: String?
    let storeUrl: String?
}
