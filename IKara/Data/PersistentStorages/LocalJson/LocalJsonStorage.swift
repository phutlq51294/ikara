//
//  LocalJsonStorage.swift
//  IKara
//
//  Created by admin on 11/11/25.
//

import Foundation

enum LocalJsonStorage {
    static func getLessonPart() -> Result<LessonPartResultDTO?, Error> {
        do {
            return .success(try JsonHelper.decode(LessonPartResultDTO.self, from: "lesson_quiz"))
        } catch {
            return .failure(error)
        }
    }
}
