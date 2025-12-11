//
//  Lesson.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Foundation

struct LessonPartResult {
    let parts: [LessonPart]
}

struct LessonPart {
    let id: String
    let title: String
    let lessons: [Lesson]
}

struct Lesson {
    let id: String
    let lessonTitle: String
    let videoUrl: String?
    let lessonFocus: [String]
    let questions: [Question]
    var status: String
}

struct Question {
    let id: String
    let question: String
    let options: [String]
    let correctAnswer: String
}

struct LessonProcessPart: Codable {
    let parts: [LessonProcess]
}

struct LessonProcess: Codable {
    let id: Int
    var process: Int
    var status: String
}
