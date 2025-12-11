import SwiftUI

struct LessonQuestion {
    let id: Int
    let question: String
    let options: [String]
    let correctAnswerIndex: Int
}

struct SelectedLesson {
    let progress: Binding<Double>
    let title: String
    let image: String
    let videoURL: String
    let description: String
    let focusPoints: [String]
    let questions: [LessonQuestion]
}

enum LessonQuestionsData {
    // Dữ liệu câu hỏi hiện được lấy từ Firebase thông qua LessonViewModel
    // Method này được giữ lại để tương thích với preview code
    static func questions(forLesson lessonNumber: Int) -> [LessonQuestion] {
        // Trả về mảng rỗng vì dữ liệu được lấy từ Firebase
        // Preview code nên sử dụng dữ liệu mẫu trực tiếp
        return []
    }
}
