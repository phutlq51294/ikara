//
//  Performance.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

struct PerformanceResult {
    let performanceLessons: [Performance]
}

struct Performance: Identifiable, Hashable {
    let id: String
    let karaokeLink: String
    let teachSingLink: String
    let thumbnailLink: String
    let midiLink: String
    let lyricsLink: String
    let songTitle: String
    let singerName: String
    let teachSingTitle: String
    let teachSingInstruct: String
    
    static var empty: Self {
        .init(
            id: "",
            karaokeLink: "",
            teachSingLink: "",
            thumbnailLink: "",
            midiLink: "",
            lyricsLink: "",
            songTitle: "",
            singerName: "",
            teachSingTitle: "",
            teachSingInstruct: ""
        )
    }
}
