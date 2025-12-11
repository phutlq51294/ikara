//
//  PracticeDetailViewModel+AudioKitRecorderDelegate.swift
//  IKara
//
//  Created by Admin on 25/11/2025.
//

import SwiftUI

// MARK: - AudioKitRecorderDelegate
extension PracticeDetailViewModel: AudioKitRecorderPracticeDelegate {
    func onMidi(_ midi: Int) {
        cursorMidi = Double(midi)
    }
    
    func onTutorialFinish() {
        if isPlayingTutorital {
            isPlayingTutorital = false
        }
        if isPracticePlaying {
            isPracticePlaying = false
            showResult = true
            let finalScore = PracticeScoreManager.shared.calculateScore(notes: midiNotes)
            score = finalScore
            
            let facebookId = user?.facebookId ?? "123456789"
            practice.score = score
            practiceUsecase.setPracticeScore(facebookId: facebookId, practice: practice)
            
            if self.score >= 25 {
                if let currentIndex = self.practiceParts.firstIndex(where: { $0.id == practice.id }),
                   currentIndex + 1 < self.practiceParts.count {
                    var nextPart = self.practiceParts[currentIndex + 1]
                    nextPart.status = StatusLesson.ready.rawValue
                    self.practiceUsecase.setOpenNextPracticePart(facebookId: facebookId, practice: nextPart)
                }
            }
            PracticeScoreManager.shared.reset()
            pausePratice()
        }
    }
}
