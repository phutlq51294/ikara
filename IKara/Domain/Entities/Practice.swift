//
//  PracticePartResult.swift
//  IKara
//
//  Created by Admin on 18/11/25.
//
//
//  Practice.swift
//  IKara
//
//  Created by admin on 11/17/25.
//

import Foundation

struct PracticeListResult {
	var parts: [Practice]
}

struct Practice: Encodable {
	let id: Int
	let name: String
	let image: String
	let description: String
    var score: Int
    var status: String
	let mp3Url: String
	let midiUrl: String

	static var empty: Practice {
		Practice(
			id: 0,
			name: "",
			image: "",
			description: "",
			score: 0,
			status: "",
			mp3Url: "",
			midiUrl: ""
		)
	}
}
