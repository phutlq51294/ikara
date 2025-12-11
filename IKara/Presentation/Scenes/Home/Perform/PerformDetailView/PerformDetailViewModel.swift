//
//  PerformDetailViewModel.swift
//  IKara
//
//  Created by admin on 17/11/25.
//

import SwiftUI
import Combine

class PerformDetailViewModel: ObservableObject {
    @Injected var performUseCase: PerformUsecase
    
    let lesson: Performance
    @Published var isPresentAudioView: Bool = false
    
    @Published var videoPlayerManager = VideoPlayerManager()
    
    @Published var detailViewModel: PerformAudioViewModel?
    
    // MARK: - Download Properties
    @Published var progress: Double = 0.0
    @Published var downloadBeatFetchState: AppFetchState = .idle
    @Published var downloadMidiFetchState: AppFetchState = .idle
        
    private var cancellables = Set<AnyCancellable>()
    
    init(lesson: Performance) {
        self.lesson = lesson
    }
    
    func onInitial() {
        downloadBeat()
        downloadMidi()
    }
    
    func stopVideo() {
        videoPlayerManager.isPlaying = false
        videoPlayerManager.sharedPlayer?.pause()
    }
    func onTrySinging() {
        PermissionUtils
            .checkRecordPermission(
                message: Lang.microphonePermission.localizedString
            ) { [weak self] isGrantedRecord in
                guard let self = self else { return }
                if isGrantedRecord {
                    stopVideo()
                    // Lấy file paths từ downloaded files
                    guard let beatInfo = FileUtils.prepareFileDestination(
                        from: lesson.karaokeLink,
                        folder: .audioRecord
                    ),
                    let midiInfo = FileUtils.prepareFileDestination(
                        from: lesson.midiLink,
                        folder: .audioRecord
                    ) else {
                        return
                    }
                    
                    // Download đã được gọi khi view appear, chỉ cần mở audio view
                    isPresentAudioView = true
                    detailViewModel = PerformAudioViewModel(
                        lesson: lesson,
                        midiPath: midiInfo.destinationURL,
                        karaokePath: beatInfo.destinationURL
                    )
                    OrientationManager.shared.forceLandscape = true
                    AppOrientation.updateOrientation(.landscapeLeft)
                }
            }
    }
    
    // MARK: - Download Beat
    func downloadBeat() {
        guard downloadBeatFetchState == .idle else { return }
        guard let info = FileUtils.prepareFileDestination(
            from: lesson.karaokeLink,
            folder: .audioRecord
        ) else {
            downloadBeatFetchState = .failed("Link không hợp lệ")
            return
        }
        
        if info.exists {
            progress = 1.0
            downloadBeatFetchState = .fetched
            return
        }
        
        downloadBeatFetchState = .loading
        performUseCase.downloadBeat(urlStr: lesson.karaokeLink, to: info.destinationURL)
            .sink(
                receiveCompletion: { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .finished:
                        self.progress = 1.0
                        self.downloadBeatFetchState = .fetched
                    case .failure(let error):
                        self.downloadBeatFetchState = .failed(error.message)
                    }
                }, receiveValue: { [weak self] result in
                    guard let self = self else { return }
                    // Progress của beat download (0-1)
                    self.progress = Double(result.0)
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Download MIDI
    func downloadMidi() {
        guard downloadMidiFetchState == .idle else { return }
        guard let info = FileUtils.prepareFileDestination(
            from: lesson.midiLink,
            folder: .audioRecord
        ) else {
            downloadMidiFetchState = .failed("Link không hợp lệ")
            return
        }
        
        if info.exists {
            downloadMidiFetchState = .fetched
            return
        }
        
        downloadMidiFetchState = .loading
        
        performUseCase.downloadMidi(urlStr: lesson.midiLink, to: info.destinationURL)
            .sink(
                receiveCompletion: { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .finished:
                        self.downloadMidiFetchState = .fetched
                    case .failure(let error):
                        self.downloadMidiFetchState = .failed(error.message)
                    }
                }, receiveValue: { _ in }
            )
            .store(in: &cancellables)
    }
    
    deinit {
        cancellables.removeAll()
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}

enum AppOrientation {
    static func updateOrientation(_ orientation: UIInterfaceOrientation) {
        UIView.performWithoutAnimation {
            UIDevice.current.setValue(orientation.rawValue, forKey: "orientation")
            UINavigationController.attemptRotationToDeviceOrientation()
        }
    }
}
