//
//  RMRecording.swift
//  IKara
//

import RealmSwift

class RMRecording: Object {

	@Persisted(primaryKey: true)
	var id: ObjectId

	// MARK: - IDs
	@Persisted var recordingId: String?
	@Persisted var recordingIDLocal: Int?
	@Persisted var songId: Int?
	@Persisted var ownerId: String?

	// MARK: - Song Info
	@Persisted var songName: String?
	@Persisted var songUrl: String?
	@Persisted var singerName: String?
	@Persisted var thumbnailImageUrl: String?

	// MARK: - Files
	@Persisted var vocalUrl: String?
	@Persisted var onlineVocalUrl: String?
	@Persisted var onlineRecordingUrl: String?
	@Persisted var originalRecording: String?

	// MARK: - Metadata
	@Persisted var recordingTime: String?
	@Persisted var selectedLyric: String?
	@Persisted var duration: Int?
	@Persisted var delay: Int?
	@Persisted var yourName: String?
	@Persisted var recordDevice: String?
	@Persisted var performanceType: String?

	// MARK: - Social
	@Persisted var noLike: Int?
	@Persisted var viewCounter: Int?
	@Persisted var noComment: Int?

	// MARK: - Status
	@Persisted var status: Int?

	// MARK: - Effects
	@Persisted var effect: RMEffect?

	// MARK: - User Message
	@Persisted var message: String?
}
