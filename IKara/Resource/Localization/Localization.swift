//
// Copyright (C) 2024 by VN. All Rights Reserved.
//

import Foundation

// swiftlint:disable type_body_length

typealias Lang = Localization

enum Localization: String {
    // MARK: - Common
    case okTitle
    case commonTilde
    case unauthorizedTitle
    case errorTitle
    case toastNoInternetConnection
    case toastNoInternetConnectionMessage
    case toastUsingCellularDataMessage

    // MARK: - Error
    case communicationErrorTitle
    case loginErrorTitle
    case systemErrorTitle
    case badRequestMessage
    case forbiddenMessage
    case contentNotFoundMessage
    case timeoutMessage
    case otherErrorMessage
    case messageErrorWhenJoinMutilTime
    case messageErrorWhenLessonEnd
    case exitLessonButtonText
    case messsageErrorWhenLessonForceEnd
    case messageLessonPreparingByHost
    case unauthorizedMessage
    case zoomOtherError
    case messsageZoomOtherError
    case zoomDisconnectedError
    case messsageZoomDisconnectedError
    // MARK: - Tabar
    case lesson
    case practiceSinging
    case me
    case perform
    case aiChat
    case completedLessons
    case topOfTheCharts
    case achievement
    case overview
    case more
    case basiclevel

    // MARK: - Login
    case loginWithMobile
    case loginWithFB
    case loginWithGoogle
    case loginWithApple
    case loginSubtitle
    case loginTermsPrefix
    case loginTermsPrivacy
    case loginTermsAnd
    case loginTermsUsage
    case loginRecentTitle
    case loginWithOtherAccount
    case loginRecentBadge

    // MARK: - Settings
    case settings
    case support
    case reportBug
    case cleanup
    case version
    case account
    case privacyPolicy
    case cancelAccount
    case logout
    case close
    case error
    case loadingLogout
    // MARK: - Profile
    case editProfile
    case save
    case send
    case avatar
    case displayName
    case status
    case profilePhoto
    case takePhoto
    case chooseFromLibrary
    case cancel
    case updateFailed
    case updatingInfo
    case nameChangeLimit
    case enterDisplayName
    case enterStatus
    case enterPhoneNumber
    case defaultIntroText
    // MARK: - Practice
    case level1
    case level2
    case level3
    case level4
    case level
    case easy
    case medium
    case hard
    case locked
    case start
    case hummingSao
    case hummingThangTu
    case hummingWithDrum
    case practiceTitle1
    case practiceTitle2
    case practiceTitle3
    case practiceTitle4
    case practiceTitle5
    case practiceTitle6
    case practiceTitle7
    case practiceTitle8
    case practiceTitle9
    case practiceTitle10
    case currentStars
    case enterScore
    case score
    case starRequirements
    case starRequirement1
    case starRequirement2
    case starRequirement3
	case introTutorial
	case tutorialTitle
	case practiceResultTitle
	case practiceResult0
	case practiceResult1
	case practiceResult2
	case practiceResult3
    // MARK: - Lessons
    
    // MARK: - Perform
    case nguoiLaThangQua
    case performanceCount
    case performanceCountShort
    case recordAgain
    case exit
    // MARK: - AI Chat
    case aiChatTitle
    // MARK: - OTP
    case loginWithPhone
    case verifyPhone
    case enterOTP
    case enterPhoneForOTP
    case sendOTP
    case resendOTP
    case pleaseWait
    case toGetOTP
    case verifying
    case sendingOTP
    case authenticationInfo
    case phoneNumber
    case userID
    case accessToken
    case authenticationSuccess
    case processingLogin
    // MARK: - Dialog
    case reminder
    case logoutConfirm
    case cancelLessonConfirm
    case no
    case confirm
    case trackingPermission
    case trackingPermissionMessage
    case install
    case userCancelledFacebook
    case noAccessToken
    case googleNotConfigured
    case loginFailed
    case noIdToken
    // MARK: - Preview
    case previewUserName
    // MARK: - Cleanup
    case cleanupTitle
    case junkFiles
    case beatFiles
    case unprocessedRecordings
    case deleteButton
    // MARK: - Report Bug
    case reportBugTitle
    case beatBug
    case appBug
    case securityBug
    case otherBug
    case detailedDescription
    case enterContent
    case sendButton
    // MARK: - Cancel Account
    case cancelAccountTitle
    case cancelAccountHeader
    case cancelAccountOption1Title
    case cancelAccountOption1Detail
    case cancelAccountOption2Title
    case cancelAccountOption2Detail
    case cancelAccountOption3Title
    case cancelAccountOption3Detail
    case cancelAccountOption4Title
    case cancelAccountOption5Title
    case cancelAccountNextButton
    case cancelAccountStep2Title
    case cancelAccountStep2Notice
    case cancelAccountStep2Note
    case cancelAccountStep2Detail1
    case cancelAccountStep2Detail2
    case cancelAccountStep2Detail3
    case cancelAccountStep2Detail4
    case cancelAccountStep2Detail5
    case cancelAccountStep2Detail6
    case cancelAccountStep2Detail7
    case cancelAccountStep2Detail8
    case cancelAccountStep2ConfirmButton
    case cancelAccountStep2Description
    // MARK: - Delete Account
    case processingDeleteAccount
    case deleteAccountError
    case ok

    // MARK: - Onboarding
    case onboardingContinue
    case onboardingGenreTitle
    case onboardingGenreDescription
    case onboardingTargetTitle
    case onboardingTargetDescription
    case onboardingGenreFolk
    case onboardingGenreClassical
    case onboardingGenreRed
    case onboardingGenreYellow
    case onboardingGenrePop
    case onboardingGenreRevolutionary
    case onboardingGenreCountryside
    case onboardingTargetEntertainment
    case onboardingTargetCompose
    case onboardingTargetCommunity
    case onboardingTargetRhythm
    case onboardingTargetOther
    // MARK: - Lesson Questions
    case answerQuestions
    case noQuestionsForLesson
    case goBack
    case complete
    case backToLesson
    case perfectScoreMessage
    case goodScoreMessage
    case averageScoreMessage
    case needPracticeMessage
    case lessonProgress
    case exitedPractice
    // MARK: - Pitch Range
    case showHighestAndLowestNotes
    case tryAgain
    case selectVoiceType
    case selectVoiceTypeForAccuracy
    case voiceTypeMale
    case voiceTypeFemale
    case voiceTypeMaleSubtitle
    case voiceTypeFemaleSubtitle
    case voiceTypeMaleRange
    case voiceTypeFemaleRange
    case measureVoiceRange
    case measureVoiceRangeDescription
    case voiceRangeNotDetected
    case selectVoiceTypeToStart
    case startingMicrophone
    case singNaturallyFor15Seconds
    case processingVoiceRange
    case notEnoughData
    case voiceRangeCompleted
    case selectVoiceTypeDescription
    // MARK: - Profile Edit
    case enterName
    case addStatus
    case closeButton
    case enterNamePlaceholder
    case enterStatusPlaceholder
    case uploadingImage
    case userIdPrefix
    case characterCountFormat
    case completedQuestionsMessage
    case nextQuestion
    case voiceRangeApproximately
    case focusPointsForThisSession
    case lessonNumberFormat
    case genderMale
    case genderFemale
    case notificationChangeName
    // MARK: - OTP Login
    case pleaseEnterPhoneNumber
    case invalidPhoneNumber
    case processingPreviousRequest
    case verificationIDNotFound
    case pleaseEnterOTP
    case loginResultNotFound
    case incorrectOTP
    case accessTokenNotFound
    case pleaseWaitBeforeResend
    case deviceBlockedTooManyRequests
    case tooManyRequests
    case networkError
    case verificationCodeExpired
    case sessionExpired
    case otpMustBe6Digits
    case errorGettingAccessToken
    
    // MARK: - Luyện thở
    case volume
    case breath
    case practiceBreath
    case practiceBreathWith
    case createSoundAndKeepIn
    case second
    case maintain
    case stableVolume
   
    case rhythm
    case tapToStart
    case tap
    
    case rhythmPerfect
    case rhythmEarly
    case rhythmLate
    case rhythmMissed
    case rhythmRest
    case rhythmBasicTitle
    case trySinging
    case restart
    case conclude
    case nextLession
    case rhythmWellDone
    case rhythmTryAgain
    case letStart
    case rhythmIntroSkipMessage
    case rhythmIntroUnderstood
    case yourScore
    case needToTryHarder
    
    case sendReportBug
    case logoutTitle
    case noInternetConnection
    
    case doYouWantToRestart
    case doYouWantToExit
    case agree
    case decline
    case requestAccessMic
    case microphonePermission
}

// MARK: - Computed Properties
extension Localization {
    var localizedString: String {
        rawValue.localizedString
    }
}
// swiftlint:enable type_body_length
