//
//  Lyric.swift
//  IKara
//
//  Tương ứng với Lyric.java trên Android
//

import Foundation

public struct Lyric {

	// MARK: - Constants

	public static let plaintext: Int = 0
	public static let xml: Int = 1

	// MARK: - Fields (mapping từ Lyric.java)

	public var id: Int?              // _id
	public var key: String?
	public var privatedId: Int?
	public var ownerId: String?
	public var url: String?
	public var content: String?
	public var openningNo: Int?
	public var totalRating: Int?
	public var ratingCount: Int?
	public var date: String?
	public var yourRating: Int?
	public var type: Int?
	public var songId: Int?
	public var owner: UserModel?
	public var gender: String?
}


