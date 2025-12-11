//
//  LeesonViewModel
//  IKara
//
//  Created by MTDU on 9/7/25.
//

import SwiftUI
import Combine

@MainActor
class LessonViewModel: ObservableObject {
    
    @Injected var lessonUsecase: LessonUsecase
    
    @Published var lessonProgress: [Double] = []
    @Published var selectedLesson: SelectedLesson?
    @Published var lessonParts: [LessonPart] = []
    @Published var isPresentedDetail: Bool = false
    @Published var detailViewModel: LessonDetailViewModel?
    @Published var fetchState: AppFetchState = .idle
    @Published var showErrorDialog = false
    
    private var cancellables = Set<AnyCancellable>()
    private var isFetchingLessonProgress = false
    
    var userFacebookId: String? {
        UserManager.shared.getCurrentUser()?.facebookId
    }
    
    init() {}

    // MARK: - Lesson Access Logic
    func canAccessLesson(_ lessonIndex: Int) -> Bool {
        guard lessonIndex >= 0 else { return false }
        
        if lessonIndex == 0 {
            return true
        }
        
        // Chỉ mở bài tiếp theo khi bài trước đã hoàn thành 100% (tất cả câu đã trả lời)
        return isLessonCompleted(lessonIndex - 1)
    }
    
    func getLesson() {
        guard fetchState == .idle else { return }
        fetchState = .loading
        
        lessonUsecase.getLessons()
            .map {
                return $0?.parts ?? []
            }
            .receive(on: DispatchQueue.main)
            .timeout(.seconds(10), scheduler: DispatchQueue.main, customError: {
                NSError(
                    domain: "NetworkError",
                    code: -1001,
                    userInfo: [NSLocalizedDescriptionKey: "Không thể kết nối đến server"]
                )
            })
            .sink { [weak self] completion in
                guard let self = self else { return }
                switch completion {
                case .finished:
                    // Kiểm tra nếu không có dữ liệu sau khi finished, có thể là lỗi
                    if self.lessonParts.isEmpty {
                        self.fetchState = .failed("Không thể tải dữ liệu")
                        self.showErrorDialog = true
                    } else {
                        self.fetchState = .fetched
                    }
                case .failure(let error):
                    self.fetchState = .failed(error.localizedDescription)
                    self.showErrorDialog = true
                }
            } receiveValue: { [weak self] lessons in
                guard let self = self else { return }
                self.lessonParts = lessons
                self.ensureProgressCapacityForLessonCount()
            }
            .store(in: &cancellables)
    }
    
    func getLessonProgress() {
        guard !isFetchingLessonProgress else { return }
        guard let facebookId = userFacebookId, !facebookId.isEmpty else {
            print("[LessonViewModel] Missing facebookId, skip getLessonProgress")
            return
        }
        
        isFetchingLessonProgress = true
        lessonUsecase.getLessonProgress(facebookId: facebookId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isFetchingLessonProgress = false
                if case let .failure(error) = completion {
                    print("[LessonViewModel] getLessonProgress error: \(error.localizedDescription)")
                }
            } receiveValue: { [weak self] progress in
                self?.applyRemoteProgress(progress)
            }
            .store(in: &cancellables)
    }
    
    func onErrorDialogDismiss() {
        showErrorDialog = false
        fetchState = .idle
    }
    
    // MARK: - Helper Functions để lấy dữ liệu từ lessonParts
    private func getAllLessons() -> [Lesson] {
        lessonParts.flatMap { $0.lessons }
    }
    
    private func getLesson(at index: Int) -> Lesson? {
        let allLessons = getAllLessons()
        guard index >= 0 && index < allLessons.count else {
            return nil
        }
        return allLessons[index]
    }
    
    private func getLessonPart(at partNumber: Int) -> LessonPart? {
        guard partNumber >= 1 && partNumber <= lessonParts.count else {
            return nil
        }
        return lessonParts[partNumber - 1]
    }
    
    private func getLessonTitle(at index: Int) -> String {
        guard let lesson = getLesson(at: index) else {
            return "Lesson \(index + 1)"
        }
        return lesson.lessonTitle
    }
    
    func getPartTitle(for partNumber: Int) -> String {
        guard let part = getLessonPart(at: partNumber) else {
            return "Part \(partNumber)"
        }
        return part.title
    }
    
    func getLessonTitleForView(at index: Int) -> String {
        getLessonTitle(at: index)
    }
    
    func getLessonIndicesForPart(_ partNumber: Int) -> [Int] {
        guard partNumber >= 1 && partNumber <= lessonParts.count else {
            return []
        }
        
        // Tính tổng số lessons trong các parts trước đó
        var startIndex = 0
        for ii in 0..<(partNumber - 1) {
            startIndex += lessonParts[ii].lessons.count
        }
        
        // Lấy số lessons trong part hiện tại
        let part = lessonParts[partNumber - 1]
        let count = part.lessons.count
        
        // Trả về mảng indices
        return Array(startIndex..<(startIndex + count))
    }
    
    private func getQuestionsForLesson(at index: Int) -> [LessonQuestion] {
        guard let lesson = getLesson(at: index) else {
            print("[LessonViewModel] Warning: Lesson at index \(index) not found")
            return []
        }
        print("[LessonViewModel] Getting questions for lesson at index \(index): \(lesson.questions.count) questions found")
        return lesson.questions.enumerated().compactMap { questionIndex, question in
            // Validate question data
            guard !question.question.isEmpty,
            !question.options.isEmpty else {
                print("[LessonViewModel] Warning: Question at index \(questionIndex) has empty data")
                return nil
            }
            
            // Find correct answer index
            guard let correctAnswerIndex = question.options.firstIndex(of: question.correctAnswer) else {
                print("[LessonViewModel] Warning: Correct answer '\(question.correctAnswer)' not found in options for question \(questionIndex)")
                // Fallback to first option if not found
                return LessonQuestion(
                    id: generateQuestionId(lessonIndex: index, questionIndex: questionIndex),
                    question: question.question,
                    options: question.options,
                    correctAnswerIndex: 0
                )
            }
            
            return LessonQuestion(
                id: generateQuestionId(lessonIndex: index, questionIndex: questionIndex),
                question: question.question,
                options: question.options,
                correctAnswerIndex: correctAnswerIndex
            )
        }
    }
    
    private func generateQuestionId(lessonIndex: Int, questionIndex: Int) -> Int {
        // Use lesson index and question index to generate unique ID
        // Format: lessonIndex * 1000 + questionIndex + 1
        // This supports up to 999 questions per lesson
        return (lessonIndex + 1) * 1000 + questionIndex + 1
    }
    
    // MARK: - Helper Functions
    private func getVideoURL(for lessonIndex: Int) -> String {
        guard let lesson = getLesson(at: lessonIndex) else {
            return ""
        }
        return lesson.videoUrl ?? ""
    }
    
    private func getLessonFocus(for lessonIndex: Int) -> [String] {
        guard let lesson = getLesson(at: lessonIndex) else {
            return []
        }
        return lesson.lessonFocus
    }
    
    private func isLessonCompleted(_ lessonIndex: Int) -> Bool {
        guard lessonIndex >= 0 else { return false }
        return progressValue(for: lessonIndex) >= 100
    }
    
    // MARK: - Lesson Selection Logic
    @discardableResult
    func selectLesson(_ lessonIndex: Int) -> Bool {
        guard canAccessLesson(lessonIndex) else {
            ToastUtils.showToastMessage(message: "Bạn cần hoàn thành bài học trước để mở khoá.")
            return false
        }
        
        ensureProgressCapacity(for: lessonIndex)
        guard lessonIndex >= 0 && lessonIndex < lessonProgress.count else { return false }
        print("[LessonViewModel] selectLesson(\(lessonIndex)) được gọi")
        selectedLesson = SelectedLesson(
            progress: Binding(
                get: { self.lessonProgress[lessonIndex] },
                set: { newValue in self.updateProgress(at: lessonIndex, to: newValue) }
            ),
            title: getLessonTitle(at: lessonIndex),
            image: "lesson\(lessonIndex + 1)",
            videoURL: getVideoURL(for: lessonIndex),
            description: Localization.focusPointsForThisSession.localizedString,
            focusPoints: getLessonFocus(for: lessonIndex),
            questions: getQuestionsForLesson(at: lessonIndex)
        )
        detailViewModel = LessonDetailViewModel(
            title: getLessonTitle(at: lessonIndex),
            videoURL: getVideoURL(for: lessonIndex),
            description: Localization.focusPointsForThisSession.localizedString,
            focusPoints: getLessonFocus(for: lessonIndex),
            questions: getQuestionsForLesson(at: lessonIndex)
        )
        print("[LessonViewModel] selectedLesson được set cho lesson\(lessonIndex + 1)")
        return true
    }
    
    // MARK: - Lesson State Logic
    func isLessonInProgress(_ lessonIndex: Int) -> Bool {
        guard lessonIndex >= 0 else { return false }
        
        let progress = progressValue(for: lessonIndex)
        guard progress < 100 else { return false }
        
        if lessonIndex == 0 {
            return true
        }
        
        return isLessonCompleted(lessonIndex - 1)
    }
}
