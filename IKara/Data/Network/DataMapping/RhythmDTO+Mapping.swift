//
//  LessonDTO.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import RealmSwift

struct RhythmPartResultDTO: Codable {
    let parts: [RhythmPartDTO]
    
    func toDomain() -> RhythmPartResult {
        RhythmPartResult(parts: parts.map {
            $0.toDomain()
        })
    }
}

struct RhythmPartDTO: Codable {
    let id: Int?
    let title: String?
    let pattern: String?
    let score: Int?
    let status: String?
    
    func toDomain() -> RhythmPart {
        return RhythmPart(
            id: id ?? 0,
            title: title ?? "",
            pattern: pattern ?? "",
            score: score ?? 0,
            status: status ?? StatusLesson.locked.rawValue
        )
    }
}
