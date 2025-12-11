//
//  FamilyModel.swift
//  IKara
//
//  Created by MTDU on 28/5/25.
//

import Foundation

public struct FamilyModel: Codable {
	// MARK: - Basic Family Info
	public let id: Int64?
	public let uid: Int?
	public let name: String?
	public let description: String?
	public let thumbnail: String?
	public let owner: FamilyOwner?
	public let totalScore: Int?
	public let totalMember: Int?
	public let totalRecording: Int?
	public let level: Int?
	public let levelColor: String?
	public let rank: Int?
	public let minScoreOfNextLevel: Int?
	public let minScoreOfCurrentLevel: Int?
	public let maxMember: Int?
	public let maxSubLeader: Int?
	public let subLeadersId: [String]?
	public let status: String?
	public let liveRoom: FamilyLiveRoom?
	public let versionInviteMessage: Int?
	public let statusInviteMessage: Int?
	
	// MARK: - Custom Coding Keys
	private enum CodingKeys: String, CodingKey {
		case id, uid, name, description, thumbnail, owner
		case totalScore, totalMember, totalRecording, level, levelColor, rank
		case minScoreOfNextLevel, minScoreOfCurrentLevel, maxMember, maxSubLeader
		case subLeadersId, status, liveRoom, versionInviteMessage, statusInviteMessage
	}
	
	// MARK: - Initializer
	public init(
		id: Int64? = nil,
		uid: Int? = nil,
		name: String? = nil,
		description: String? = nil,
		thumbnail: String? = nil,
		owner: FamilyOwner? = nil,
		totalScore: Int? = nil,
		totalMember: Int? = nil,
		totalRecording: Int? = nil,
		level: Int? = nil,
		levelColor: String? = nil,
		rank: Int? = nil,
		minScoreOfNextLevel: Int? = nil,
		minScoreOfCurrentLevel: Int? = nil,
		maxMember: Int? = nil,
		maxSubLeader: Int? = nil,
		subLeadersId: [String]? = nil,
		status: String? = nil,
		liveRoom: FamilyLiveRoom? = nil,
		versionInviteMessage: Int? = nil,
		statusInviteMessage: Int? = nil
	) {
		self.id = id
		self.uid = uid
		self.name = name
		self.description = description
		self.thumbnail = thumbnail
		self.owner = owner
		self.totalScore = totalScore
		self.totalMember = totalMember
		self.totalRecording = totalRecording
		self.level = level
		self.levelColor = levelColor
		self.rank = rank
		self.minScoreOfNextLevel = minScoreOfNextLevel
		self.minScoreOfCurrentLevel = minScoreOfCurrentLevel
		self.maxMember = maxMember
		self.maxSubLeader = maxSubLeader
		self.subLeadersId = subLeadersId
		self.status = status
		self.liveRoom = liveRoom
		self.versionInviteMessage = versionInviteMessage
		self.statusInviteMessage = statusInviteMessage
	}
}

// MARK: - Family Owner
public struct FamilyOwner: Codable {
	public let userId: String?
	public let name: String?
	public let totalScore: Int?
	public let facebookId: String?
	public let profileImageLink: String?
	public let location: String?
	public let gender: String?
	public let uid: Int?
	public let level: Int?
	public let levelColor: String?
	public let pinNumberLiveRoom: Int?
	public let timePinStart: Int?
	
	private enum CodingKeys: String, CodingKey {
		case userId, name, totalScore, facebookId, profileImageLink
		case location, gender, uid, level, levelColor
		case pinNumberLiveRoom, timePinStart
	}
}

// MARK: - Family Live Room
public struct FamilyLiveRoom: Codable {
	public let id: Int64?
	public let liveRoomId: String?
	public let uid: Int?
	public let name: String?
	public let description: String?
	public let owner: FamilyOwner?
	public let privacyLevel: String?
	public let type: String?
	public let status: String?
	public let thumbnail: String?
	public let noOnlineMembers: Int?
	public let queueLimit: Int?
	public let whoCanSing: String?
	public let totalGiftScore: Int?
	public let onlineLiveRoomUrl: String?
	public let expiredDate: Int64?
	public let autoRenew: Bool?
	public let domain: String?
	public let port: Int?
	public let whoCanJoin: String?
	public let kind: String?
	public let family: FamilySummary?
	
	private enum CodingKeys: String, CodingKey {
		case id, liveRoomId, uid, name, description, owner
		case privacyLevel, type, status, thumbnail, noOnlineMembers
		case queueLimit, whoCanSing, totalGiftScore, onlineLiveRoomUrl
		case expiredDate, autoRenew, domain, port, whoCanJoin, kind, family
	}
}

// MARK: - Family Summary (for nested family in liveRoom)
public struct FamilySummary: Codable {
	public let id: Int64?
	public let name: String?
	public let description: String?
	public let thumbnail: String?
	public let totalScore: Int?
	public let totalMember: Int?
	public let totalRecording: Int?
	public let level: Int?
	public let levelColor: String?
	public let minScoreOfNextLevel: Int?
	public let minScoreOfCurrentLevel: Int?
	public let status: String?
	
	private enum CodingKeys: String, CodingKey {
		case id, name, description, thumbnail, totalScore, totalMember
		case totalRecording, level, levelColor, minScoreOfNextLevel
		case minScoreOfCurrentLevel, status
	}
}

// MARK: - Extensions
public extension FamilyModel {
	/// Kiểm tra xem family có hợp lệ không
	var isValid: Bool {
		return id != nil && id != 0
	}
	
	/// Lấy tên hiển thị của family
	var displayName: String {
		return name ?? "Unknown Family"
	}
	
	/// Kiểm tra xem family có thumbnail không
	var hasThumbnail: Bool {
		return thumbnail != nil && !(thumbnail?.isEmpty ?? true)
	}
	
	/// Lấy URL thumbnail nếu có
	var thumbnailURL: URL? {
		guard let thumbnail = thumbnail, !thumbnail.isEmpty else { return nil }
		return URL(string: thumbnail)
	}
	
	/// Kiểm tra xem family có live room không
	var hasLiveRoom: Bool {
		return liveRoom != nil
	}
	
	/// Kiểm tra xem user có phải là owner không
	func isOwner(userId: String?) -> Bool {
		return owner?.userId == userId
	}
	
	/// Kiểm tra xem user có phải là sub leader không
	func isSubLeader(userId: String?) -> Bool {
		guard let userId = userId, let subLeadersId = subLeadersId else { return false }
		return subLeadersId.contains(userId)
	}
}
