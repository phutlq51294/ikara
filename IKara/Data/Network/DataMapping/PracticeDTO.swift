//
//  PracticeDTO.swift
//  IKara
//
//  Created by admin on 17/11/25.
//
import Foundation

struct PracticeResponseDTO: Codable {
	let parts: [PracticeDTO]

	func toDomain() -> PracticeListResult {
		.init(parts: parts.map { $0.toDomain() })
	}
}

struct PracticeDTO: Codable, Identifiable {
	let id: Int
	let name: String
	let image: String
	let description: String
    let score: Int?
    let status: String?
	let mp3Url: String
	let midiUrl: String

	func toDomain() -> Practice {
		.init(
			id: id,
			name: name,
			image: image,
			description: description,
			score: score ?? 0,
			status: status ?? StatusLesson.locked.rawValue,
			mp3Url: mp3Url,
			midiUrl: midiUrl
		)
	}
}
