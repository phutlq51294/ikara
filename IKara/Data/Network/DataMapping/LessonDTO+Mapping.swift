//
//  LessonDTO.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import RealmSwift

struct LessonPartResultDTO: Codable {
    let parts: [LessonPartDTO]
    
    func toDomain() -> LessonPartResult {
        LessonPartResult(parts: parts.map {
            $0.toDomain()
        })
    }
}

struct LessonPartDTO: Codable {
    let id: String?
    let title: String?
    let lessons: [LessonDTO]
    
    func toDomain() -> LessonPart {
        return LessonPart(
            id: id ?? "",
            title: title ?? "",
            lessons: lessons.map {
                $0.toDomain()
            }
        )
    }
}

struct LessonDTO: Codable {
    let id: String?
    let lessonTitle: String?
    let questions: [QuestionDTO]
    let lessonFocus: [String]
    let videoUrl: String?
    let status: String?
    
    func toDomain() -> Lesson {
        return Lesson(
            id: id ?? "",
            lessonTitle: lessonTitle ?? "",
            videoUrl: videoUrl,
            lessonFocus: lessonFocus,
            questions: questions.map { $0.toDomain() },
            status: status ?? StatusLesson.locked.rawValue
        )
    }
}

struct QuestionDTO: Codable {
    let id: String?
    let question: String?
    let options: [String]
    let correctAnswer: String?

    func toDomain() -> Question {
        return Question(
            id: id ?? "",
            question: question ?? "",
            options: options,
            correctAnswer: correctAnswer ?? ""
        )
    }
}

extension RMLessonPart {
    convenience init(from dto: LessonPartDTO) {
        self.init()
        self.id = (try? ObjectId(string: dto.id ?? "")) ?? ObjectId.generate()
        self.title = dto.title ?? ""
        self.lessons.append(
            objectsIn: dto.lessons.map {
                RMLesson(from: $0)
            }
        )
    }
    
    func toDomain() -> LessonPart {
        .init(
            id: id.stringValue,
            title: title,
            lessons: Array(lessons).map {
                $0.toDomain()
            }
        )
    }
}

extension RMLesson {

    convenience init(from dto: LessonDTO) {
        self.init()
        self.id = (try? ObjectId(string: dto.id ?? "")) ?? ObjectId.generate()
        self.title = dto.lessonTitle ?? ""
        self.questions.append(
            objectsIn: dto.questions.map {
                RMQuestion(from: $0)
            }
        )
    }
    
    func toDomain() -> Lesson {
        .init(
            id: id.stringValue,
            lessonTitle: title,
            videoUrl: nil,
            lessonFocus: [],
            questions: Array(questions).map {
                $0.toDomain()
            },
            status: StatusLesson.locked.rawValue
        )
    }
}

extension RMQuestion {
    convenience init(from dto: QuestionDTO) {
        self.init()
        self.id = (try? ObjectId(string: dto.id ?? "")) ?? ObjectId.generate()
        self.question = dto.question ?? ""
        self.correctAnswer = dto.correctAnswer ?? ""
        self.options.append(objectsIn: dto.options)
    }

    func toDomain() -> Question {
        .init(
            id: id.stringValue,
            question: question,
            options: Array(options),
            correctAnswer: correctAnswer
        )
    }
}
