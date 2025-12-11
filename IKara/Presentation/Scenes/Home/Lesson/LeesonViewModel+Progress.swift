//
//  LeesonViewModel+Progress.swift
//  IKara
//
//  Created by MTDU on 9/7/25.
//

import SwiftUI
import Combine

// MARK: - Progress Management
extension LessonViewModel {
    func progressValue(for lessonIndex: Int) -> Double {
        guard lessonIndex >= 0,
              lessonProgress.indices.contains(lessonIndex) else { return 0 }
        return lessonProgress[lessonIndex]
    }

    func updateProgress(at index: Int, to newValue: Double) {
        ensureProgressCapacity(for: index)
        guard lessonProgress.indices.contains(index) else { return }
        
        let clampedValue = min(max(newValue, 0), 100)
        let updatedValue = max(lessonProgress[index], clampedValue)
        
        guard updatedValue != lessonProgress[index] else { return }
        
        lessonProgress[index] = updatedValue
        ensureProgressCapacity(for: index + 1)
        ensureProgressCapacityForLessonCount()
        syncLessonProgressToFirebase(for: index)
    }
    
    func applyRemoteProgress(_ progressPart: LessonProcessPart?) {
        guard let parts = progressPart?.parts, !parts.isEmpty else {
            ensureProgressCapacityForLessonCount()
            return
        }
        
        for part in parts {
            let index = max(part.id - 1, 0)
            ensureProgressCapacity(for: index)
            let clampedProcess = max(0, min(part.process, 100))
            lessonProgress[index] = Double(clampedProcess)
        }
        
        ensureProgressCapacityForLessonCount()
    }
    
    func ensureProgressCapacity(for index: Int) {
        guard index >= 0 else { return }
        if lessonProgress.count <= index {
            let missing = index - lessonProgress.count + 1
            lessonProgress.append(contentsOf: Array(repeating: 0.0, count: missing))
        }
    }
    
    func ensureProgressCapacityForLessonCount() {
        let total = totalLessonCount
        guard total > 0 else { return }
        ensureProgressCapacity(for: total - 1)
    }
    
    private var totalLessonCount: Int {
        lessonParts.reduce(0) { $0 + $1.lessons.count }
    }
    
    private func syncLessonProgressToFirebase(for index: Int) {
        guard let facebookId = userFacebookId, !facebookId.isEmpty else { return }
        guard lessonProgress.indices.contains(index) else { return }
        
        let status = lessonProgress[index] >= 100
        ? StatusLesson.ready.rawValue
        : StatusLesson.locked.rawValue
        let clampedProcess = Int(max(0, min(lessonProgress[index], 100)))
        
        let lessonProcess = LessonProcess(
            id: index + 1,
            process: clampedProcess,
            status: status
        )
        
        lessonUsecase.setLessonProgress(facebookId: facebookId, lesson: lessonProcess)
    }
}
