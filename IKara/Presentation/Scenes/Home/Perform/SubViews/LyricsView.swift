//
//  LyricsView.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 3/12/25.
//
import SwiftUI

struct LyricsView: View {
    let lyricsGroups: [LyricsGroupInfo]
    let currentTime: TimeInterval
    
    var body: some View {
        GeometryReader { geometry in
            let maxWidth = geometry.size.width * 3 / 4
            LyricsTableViewRepresentable(groups: lyricsGroups, maxWidth: maxWidth, currentTime: currentTime)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
