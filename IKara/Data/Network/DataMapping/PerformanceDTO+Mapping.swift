//
//  PerformanceDTO+Mapping.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

struct PerformanceResultDTO: Codable {
    let performanceLessons: [PerformanceDTO]
    
    func toDomain() -> PerformanceResult {
        .init(performanceLessons: performanceLessons.map { $0.toDomain() })
    }
}

struct PerformanceDTO: Codable {
    let id: String?
    let karaokeLink: String?
    let teachSingLink: String?
    let thumbnailLink: String?
    let midiLink: String?
    let lyricsLink: String?
    let songTitle: String?
    let singerName: String?
    let teachSingTitle: String?
    let teachSingInstruct: String?
    
    func toDomain() -> Performance {
        .init(
            id: id ?? "",
            karaokeLink: karaokeLink ?? "",
            teachSingLink: teachSingLink ?? "",
            thumbnailLink: thumbnailLink ?? "",
            midiLink: midiLink ?? "",
            lyricsLink: lyricsLink ?? "",
            songTitle: songTitle ?? "",
            singerName: singerName ?? "",
            teachSingTitle: teachSingTitle ?? "",
            teachSingInstruct: teachSingInstruct ?? ""
        )
    }
}
