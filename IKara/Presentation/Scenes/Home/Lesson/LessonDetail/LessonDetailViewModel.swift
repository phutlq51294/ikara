//
//  LessonDetailViewModel.swift
//  IKara
//
//  Created by admin on 13/11/25.
//

import SwiftUI

class LessonDetailViewModel: ObservableObject {
    // MARK: - Properties
    let title: String
    let videoURL: String
    let description: String
    let focusPoints: [String]
    let questions: [LessonQuestion]
    
    @Published var videoPlayerManager = VideoPlayerManager()
    @Published var showQuestions = false
    @Published var showResult = false
    @Published var resultScore = 0
    @Published var resultHighlight = ""
    @Published var showReviewScreen = false
    @Published var showCancelDialog = false
    @Published var currentProgress: Double = 0
    
    init(
        title: String,
        videoURL: String,
        description: String,
        focusPoints: [String],
        questions: [LessonQuestion]
    ) {
        self.title = title
        self.videoURL = videoURL
        self.description = description
        self.focusPoints = focusPoints
        self.questions = questions
    }
    
    // MARK: - Computed Properties
    var formattedTitle: String {
        var result = title
        if let range = result.range(of: " - ") {
            result.replaceSubrange(range, with: "\n")
        } else if let range = result.range(of: " – ") {
            result.replaceSubrange(range, with: "\n")
        }
        return result
    }
    
    // MARK: - Methods
    func stopVideo() {
        videoPlayerManager.isPlaying = false
        videoPlayerManager.sharedPlayer?.pause()
    }
    
    func onBackButtonTapped(
        hideTabbar: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) {
        if showQuestions {
            // Đang ở màn hình câu hỏi → show dialog
            showCancelDialog = true
        } else {
            // Đang ở màn hình xem video → back ngay
            stopVideo()
            hideTabbar()
            dismiss()
        }
    }
    
    func onAnswerQuestions() {
        showQuestions = true
        videoPlayerManager.isPlaying = false
    }
    
    func onCompleteQuestions(
        completionPercentage: Double,
        currentProgressBinding: Double,
        updateProgress: (Double) -> Void
    ) {
        currentProgress = completionPercentage
        updateProgress(max(currentProgressBinding, completionPercentage))
    }
    
    func onDismissQuestions(hideTabbar: @escaping () -> Void, dismiss: @escaping () -> Void) {
        stopVideo()
        hideTabbar()
        dismiss()
    }
    
    func onCancelDialog() {
        showCancelDialog = false
    }
    
    func onConfirmCancel(
        currentProgressBinding: Double,
        updateProgress: (Double) -> Void,
        hideTabbar: @escaping () -> Void,
        dismiss: @escaping () -> Void
    ) {
        if showQuestions {
            updateProgress(max(currentProgressBinding, currentProgress))
        }
        stopVideo()
        hideTabbar()
        dismiss()
    }
    
    func onConfirmResult() {
        showResult = false
    }
    
    deinit {
        Logger.debug(message: "\(String(describing: type(of: self))) deinit")
    }
}
