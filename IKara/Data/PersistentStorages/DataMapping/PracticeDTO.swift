//
//  PracticeDTO.swift
//  IKara
//
//  Created by admin on 17/11/25.
//
import Foundation

struct PracticeResponseDTO: Codable {
	let practices: [PracticeDTO]

	func toDomain() -> PracticeListResult {
		.init(practices: practices.map { $0.toDomain() })
	}
}

struct PracticeDTO: Codable, Identifiable {
	var id: String { name }

	let name: String
	let image: String
	let description: String
	let unlocked: Bool
	let stars: Int

	func toDomain() -> Practice {
		.init(
			id: name,
			name: name,
			image: image,
			description: description,
			unlocked: unlocked,
			stars: stars
		)
	}
}
