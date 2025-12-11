//
//  PracticeScoreManager.swift
//  IKara
//
//  Created by Admin on 25/11/25.
//
import Foundation

final class PracticeScoreManager {

	static let shared = PracticeScoreManager()

	// noteIndex → percent
	private var progress: [Int: Double] = [:]

	func updateProgress(noteIndex: Int, percent: Double) {
		let existing = progress[noteIndex] ?? 0
		progress[noteIndex] = max(existing, percent)
	}

	func calculateScore(notes: [PracticeNoteData]) -> Int {
		guard !notes.isEmpty else { return 0 }

		var totalWeighted: Double = 0
		var totalDuration: Double = 0

		for (index, note) in notes.enumerated() {
			let progressPercent = progress[index] ?? 0
			totalWeighted += progressPercent * note.duration
			totalDuration += note.duration
		}

		let result = totalWeighted / totalDuration
		return Int(result * 100)
	}

	func reset() {
		progress.removeAll()
	}
}
