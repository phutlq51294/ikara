//
//  ScenesDataSource.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import Foundation
import AVFoundation

enum AppFetchState: Equatable {
    case idle
    case loading
    case fetched
    case failed(String)
}

class VideoPlayerManager: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var showControls: Bool = true
    @Published var sharedPlayer: AVPlayer?
    // Flag để track xem currentTime có được update từ user action (slider) không
    var shouldSeekFromBinding: Bool = false
}
