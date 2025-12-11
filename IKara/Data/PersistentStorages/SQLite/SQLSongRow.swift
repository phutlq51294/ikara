//
//  SQLSongRow.swift
//  IKara
//
//  Created by Admin on 4/12/25.
//


struct SQLSongRow: Codable {
	let ids: Int?
	let songName: String?
	let singerName: String?
	let songUrl: String?
	let idLyric: Int?
	let status: Int?
	let viewCounter: Int?
	let selectedLyric: String?
	let noLike: Int?
	let noCmt: Int?
	let videoId: String?
	let likeCounter: Int?
	let dislikeCounter: Int?
	let thumbnailUrl: String?
	let duration: Int?
	let nameKoDau: String?
	let owner: String?
}
