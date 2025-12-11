//
//  RMLyric.swift
//  IKara
//

import RealmSwift

class RMLyric: Object {

	@Persisted(primaryKey: true)
	var id: ObjectId

	// MARK: - Fields
	@Persisted var lyricId: Int?          // mapping từ _id
	@Persisted var key: String?
	@Persisted var privatedId: Int?
	@Persisted var ownerId: String?
	@Persisted var url: String?
	@Persisted var content: String?
	@Persisted var openningNo: Int?
	@Persisted var totalRating: Int?
	@Persisted var ratingCount: Int?
	@Persisted var date: String?
	@Persisted var yourRating: Int?
	@Persisted var type: Int?
	@Persisted var songId: Int?
}


