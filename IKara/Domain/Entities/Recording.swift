//
//  RecordingEntity.swift
//  IKara
//
//  Created by Admin on 4/12/25.
//

import Foundation

public struct Recording {

	// MARK: - Upload / Processing State
	public var hasUpload: String?
	public var isUploading: Bool?
	public var isConvert: Bool?
	public var ptUpload: Int?
	public var hasApplyContest: Bool?
	public var isOwner: Bool?
	public var statusUpload: String?
	public var myRecord: Bool?
	public var inDataBase: Bool?
	public var isExportVideo: Bool?
	public var recordingType: String?
	public var isReviewing: Int?
	public var isProcessedAI: Bool?
	public var isExistVipRecording: Bool?
	public var existOriginalVipRecording: Bool?

	// MARK: - Owner
	public var owner: UserModel?
	public var owner2: UserModel?
	public var ownerId: String?

	// MARK: - IDs
	public var id: Int?                // thay _id
	public var recordingIDLocal: Int?
	public var recordingId: String?
	public var theVoiceId: Int?
	public var songId: Int?
	public var selectedLyric: String?

	// MARK: - Song
	public var song: Song?

	// MARK: - Files (Local & Online)
	public var vocalUrl: String?
	public var onlineVocalUrl: String?
	public var onlineVideoUrl: String?
	public var onlineVoiceUrl: String?
	public var mixedRecordingVideoUrl: String?
	public var lowMixRecordingVideoUrl: String?
	public var onlineMp3Recording: String?
	public var thumbnailImageUrl: String?
	public var onlineRecordingUrl: String?
	public var originalRecording: String?
	public var subVideoUrl: String?
	public var playWithSubVideo: String?
	public var songLocalUrl: String?        // bạn yêu cầu thêm

	// MARK: - Recording Info
	public var recordingTime: String?
	public var delay: Int?
	public var status: Int?
	public var duration: Int?
	public var lastPosition: Int?
	public var trendStatus: String?
	public var appLanguage: String?
	public var language: String?
	public var sex: String?

	// MARK: - Social Stats
	public var noLike: Int?
	public var noComment: Int?
	public var viewCounter: Int?
	public var totalRating: Int?
	public var ratingCount: Int?
	public var yourRating: Int?
	public var bitRate: Int?
	public var noChannels: Int?
	public var avgRating: Float64?
	public var yourName: String?
	public var message: String?

	// MARK: - Contest / Rank
	public var rankType: String?
	public var scorePlus: Int?
	public var score: Int?
	public var giftScore: Int?
	public var rank: Int?
	public var contestStatus: String?

	// MARK: - Device
	public var platform: String?
	public var deviceName: String?
	public var recordDevice: String?

	// MARK: - Share / Facebook
	public var fbVideoId: String?
	public var fbVideoUrl: String?
	public var fbOwnerId: String?
	public var fbPermalinkUrl: String?

	// MARK: - Performance
	public var performanceType: String?
	public var playWithMusic: Int?
	public var featCounter: Int?

	// MARK: - AI / Denoise
	public var vocalDenoiseUrl: String?
	public var isNoiseEnabled: Bool?

	// MARK: - Live
	public var fromLiveRoomId: Int?

	// MARK: - Upload
	public var typeUploadFrom: String?

	// MARK: - Effects
	public var effects: Effect?
}


// MARK: - Effects (Giống style nested struct của UserModel)
public extension Recording {

	struct Effect {
		public var musicVolume: Int?
		public var vocalVolume: Int?
		public var echo: Int?
		public var treble: Int?
		public var bass: Int?
		public var toneShift: Int?
	}
}
