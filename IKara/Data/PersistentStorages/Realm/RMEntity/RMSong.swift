//
//  RMSong.swift
//  IKara
//

import RealmSwift

class RMSong: Object {

	@Persisted(primaryKey: true)
	var id: ObjectId

	// MARK: - Basic Info
	@Persisted var songId: Int?
	@Persisted var songName: String?
	@Persisted var singerName: String?
	@Persisted var thumbnailUrl: String?
	@Persisted var songUrl: String?
	@Persisted var status : Int?
	@Persisted var counter : Int?
	@Persisted var likeCounter : Int?
	@Persisted var dislikeCounter : Int?
	@Persisted var owner: String?
	@Persisted var duration : Int?
}


