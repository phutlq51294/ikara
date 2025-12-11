//
//  LessonDTO.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import RealmSwift

struct BreathPartResultDTO: Codable {
    let parts: [BreathPartDTO]
    
    func toDomain() -> BreathPartResult {
        BreathPartResult(parts: parts.map {
            $0.toDomain()
        })
    }
}

struct BreathPartDTO: Codable {
    let id: Int?
    let title: String?
    let duration: Int?
    let type: String?
    
    func toDomain() -> BreathPart {
        return BreathPart(
            id: id ?? 0,
            title: title ?? "",
            duration: duration ?? 0,
            type: type ?? "",
        )
    }
}
