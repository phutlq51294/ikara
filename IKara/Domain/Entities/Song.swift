//
//  Song.swift
//  IKara
//
//  Created by Admin on 4/12/25.
//

import Foundation

public struct Song {

	// MARK: - Download State
	public var isDownloading: Bool?

	// MARK: - Song Basic
	public var id: Int?            // thay _id để không lỗi SwiftLint
	public var songName: String?
	public var singerName: String?
	public var singType: String?
	public var songUrl: String?
	public var mp4link: String?
	public var videoId: String?
	public var thumbnailUrl: String?
	public var appLanguage: String?

	// MARK: - Owner
	public var owner: UserModel?
	public var owner2: UserModel?

	// MARK: - Lyric
	public var approvedLyric: String?
	public var numberOfLyrics: Int?

	// MARK: - Song Info
	public var status: Int?
	public var viewCounter: Int?
	public var bpm: Int?
	public var key: String?
	public var duration: Int?
	public var likeCounter: Int?
	public var dislikeCounter: Int?
	public var counter: Int?
	public var dateTime: Double?
	public var dateTimeUpdatePosition: Int?
	public var firebaseId: String?
	public var pitchShift: Int?
	public var progress: Int?
	public var isStream: Bool?
	public var score: Double?
	public var liveRoomId: Int?
	public var toneShift: Int?
	public var isStop: Bool?

	// MARK: - Partner / Duet
	public var downloadType: String?
}
