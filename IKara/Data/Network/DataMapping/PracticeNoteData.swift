//
//  PracticeNoteData.swift
//  IKara
//
//  Created by Admin on 23/11/25.
//

import Foundation

struct PracticeNoteData: Identifiable, Equatable {
    let id = UUID()
	var midi: Int
    var startTime: Double // Real time (seconds)
	var duration: Double // Real time duration (seconds)
	var realDuration: Double // Musical time duration (beats) - giống Audacity
	var velocity: UInt8
}
