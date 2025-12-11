//
//  PitchRangeDTO+Mapping.swift
//  IKara
//
//  Created by Phien on 24/11/25.
//

// import RealmSwift

struct PitchRangeResultDTO: Codable {
    let gender: String?
    let pitchRange: String?
    
    func toDomain() -> PitchRange {
        return PitchRange(
            gender: gender ?? "",
            pitchRange: pitchRange ?? ""
        )
    }
}
