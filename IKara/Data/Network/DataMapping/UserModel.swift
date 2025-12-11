//
//  UserModel.swift
//  IKara
//
//  Created by MTDU on 28/5/25.
//
import Foundation

public struct UserModel: Codable {
	// MARK: - Basic User Info
	public var userId: String?
	public var name: String?
	public let totalScore: Int?
	public let facebookId: String?
	public var profileImageLink: String?
	public let age: Int?
	public let location: String?
	public let gender: String?
	public let friendStatus: String?
	public let followingNo: Int?
	public let frameUrl: String?
	public let followedNo: Int?
	public let uid: Int?
	public let phoneNumber: String?
	public let level: Int?
	public let levelColor: String?
	public let password: String?
	public let firebaseToken: String?
	public let accountType: String?
	public let expiredDate: String?
	public let totalIcoin: Int?
	public let autoRenew: Bool?
	public let authenticationMethod: String?
	public let isFirstLogin: Bool?
	public let isFirstRegisterPhoneNumber: Bool?
	public let minScoreOfNextLevel: Int?
	public let minScoreOfCurrentLevel: Int?
	public let familyStatus: String?
	public let typeInFamily: String?
	public let roomUserType: String?
	public let distance: Double?
	public let birthday: Int?
	public var signature: String?
	public let onPrivacyMode: Bool?
	public let pinnedRecordNumber: Int?
	public let pinnedAsk4DuetNumber: Int?
	public let isInviteToFamily: Bool?
	public let viewCounter: Int?
	public let rank: Int?
	public let percent: Double?
	public let profileImagePercent: Double?
	public let happyBirthDayDialog: Bool?
	public let isUpdateBirthday: Bool?
	public let receivedBirthdayGift: Int?
	public let isBirthday: Bool?
	public let email: String?
	public let hiddenLocation: Bool?
	public let group: String?
	public let specialGiftNo: Int?
	public let personalLanguage: String?
	public let genderItem3D: String?
	public let birthdayConfirmed: Bool?
	public let referralInfo: String?
	public let blockerFacebookId: String?
	public let blockerName: String?
	public let blockerProfileImageLink: String?
	public let blockerUid: Int?
	public let isRoomOwner: Bool?
	public let noUnseenMessage: Int?
	public let paidUser: Bool?
	public let dayUsed: Int?
	public let lastAccess: Int?
    public let lastUpdateName: Int?
    public let ask4DuetPage: Bool?
	public let confirm: String?
	
	// MARK: - Custom Coding Keys
	private enum CodingKeys: String, CodingKey {
		case userId
		case name, totalScore, facebookId, profileImageLink, age, location, gender
		case friendStatus, followingNo, frameUrl, followedNo, uid, phoneNumber
		case level, levelColor, password, firebaseToken, accountType, expiredDate
		case totalIcoin, autoRenew, authenticationMethod, isFirstLogin
		case isFirstRegisterPhoneNumber, minScoreOfNextLevel, minScoreOfCurrentLevel
		case familyStatus, typeInFamily, roomUserType, distance, birthday
		case signature, onPrivacyMode, pinnedRecordNumber, pinnedAsk4DuetNumber
		case isInviteToFamily, viewCounter, rank
		case percent, profileImagePercent, happyBirthDayDialog, isUpdateBirthday
		case receivedBirthdayGift, isBirthday, email, hiddenLocation, group
		case specialGiftNo, personalLanguage, genderItem3D, birthdayConfirmed
		case referralInfo, blockerFacebookId
		case blockerName, blockerProfileImageLink, blockerUid, isRoomOwner
		case noUnseenMessage, paidUser, dayUsed, lastAccess
		case ask4DuetPage, confirm, lastUpdateName
	}
}

// MARK: - Constants
public extension UserModel {
	/// Trạng thái không phải bạn bè
	static let notFriend = "NOTFRIEND"
	/// Trạng thái bị chặn
	static let blocked = "BLOCKED"
	/// Trạng thái bạn bè
	static let friend = "FRIEND"
	/// Trạng thái đang chờ
	static let waiting = "WAITING"
	/// Trạng thái đã xóa
	static let deleted = "DELETED"
	/// Xác nhận xóa bạn bè
	static let deleteFriend = "OK"
	/// Trạng thái chờ follow lại
	static let waitingFollowBack = "WAITING_FOLLOW_BACK"
	/// Trạng thái bị từ chối
	static let denied = "DENIED"
	/// Vai trò thành viên
	static let member = "MEMBER"
	/// Vai trò trưởng nhóm
	static let leader = "LEADER"
	/// Vai trò phó trưởng nhóm
	static let subLeader = "SUBLEADER"
	/// Vai trò bình thường
	static let normal = "NORMAL"
	/// Vai trò VIP
	static let vip = "VIP"
	/// Giới tính nữ
	static let female = "female"
	/// Giới tính nam
	static let male = "male"
	/// Vai trò tester
	static let tester = "TESTER"
	
	// MARK: - Authentication Methods
	/// Phương thức xác thực Facebook
	static let facebook = "FACEBOOK"
	/// Phương thức xác thực Google
	static let google = "GOOGLE"
	/// Phương thức xác thực Zalo
	static let zalo = "ZALO"
	/// Phương thức xác thực Apple ID
	static let apple = "APPLEID"
	/// Phương thức xác thực Account Kit
	static let accountKit = "ACCOUNTKIT"
	/// Phương thức xác thực Firebase Phone Number
	static let firebase = "FIREBASE-PHONENUMBER"
	/// Phương thức xác thực số điện thoại
	static let phoneNumberType = "PHONENUMBER"
	
	// MARK: - Room Types
	/// Vai trò người dùng trong phòng
	static let roomUser = "USER"
	/// Vai trò admin trong phòng
	static let roomAdmin = "ADMIN"
	/// Vai trò VIP trong phòng
	static let roomVip = "VIP"
	/// Vai trò MC trong phòng
	static let roomMC = "MC"
	/// Vai trò chủ phòng
	static let roomOwner = "OWNER"
	/// Vai trò tất cả mọi người
	static let roomEveryone = "EVERYONE"
	/// Vai trò quản lý
	static let manager = "MANAGER"
	/// Vai trò quản lý Icoin
	static let icmanager = "ICOIN-MANAGER"
	/// Ngôn ngữ tiếng Anh
	static let languageEnglish = "eng"
	/// Vai trò idol
	static let roleIdol = "IDOL"
	/// Vai trò cộng tác viên
	static let roleCTV = "COLLABORATOR"
	/// Vai trò hỗ trợ khách hàng
	static let roleUS = "CUSTOMER-SUPPORTER"
	/// Vai trò ca sĩ
	static let roleSinger = "SINGER"
	/// Loại duet trực tuyến
	static let typeDuetOnline = "LIVE_DUET"
	/// Trạng thái từ chối
	static let reject = "REJECT"
}

// MARK: - Enums
public extension UserModel {
	enum ProviderType: String, Codable {
		case google
		case apple
		case facebook
		case mobile
	}
}

// MARK: - Nested Types
public extension UserModel {
	struct Setting: Codable {
		public let showLocation: Bool?
	}
	
	struct ShopEquips: Codable {
		public let id: String?
		public let resourceUrl: String?
		public let type: String?
		public let colorCode: String?
		public let nameFrameUrl: String?
		public let showType: String?
	}
	
	struct FeatureNew: Codable {
		public let name: String?
		public let isNew: Bool?
		public let level: Int?
		
		public static let featureRequest = "FEATURE_REQUEST"
		public static let zodiacGame = "ZODIAC_GAME"
		public static let banner = "BANNER"
		public static let idolDuet = "IDOL_DUET"
		public static let onlineFriends = "ONLINE_FRIENDS"
		public static let levelVip = "LEVEL_VIP"
		public static let ctvData = "CTV_DATA"
	}
	
	struct SpecialGiftDiscountModel: Codable {
		// Add properties as needed
	}
}
