//
//  ImageDefine.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import SwiftUI

typealias Img = ImageDefine.CustomImage
typealias SysImg = ImageDefine.SysImage

enum ImageDefine {
    enum CustomImage: String {
        var desc: String {
            return rawValue
        }
        
        // Icons
        case icLesson
        case icLessonSelected
        case icRhythm
        case icRhythmSelected
        case icPractice
        case icPracticeSelected
        case icPerform
        case icPerformSelected
        case icBreath
        case icBreathSelected
        case icSettings
        case icYellowMedal
        case icBlueMusic
        case icBlueMe
        case icCamera
        case icGrayMedal
        case icArrow
        case backgroundExample
        case portraitEx
        case lessonFrame
        case musicNote
        case icSettingsGray
        case icLogin
        case icLogin2
        case icFB
        case icGoogle
        case icMobile
        case icApple
        case CloseX
        case avatar
        case icFBblue
        case icMobileBlack
        case icBack
        case icEdit
        case DotLine
        case lesson1
        case lesson2
        case lesson3
        case icLock
        case practiceBackGround
        case practiceBackGround2
        case icStarActive
        case icStarInactive
        case Defauftavatar
        case icEditCamera
        case icMale
        case icFemale
        case icSelectedPurple
        case icSelected
        case icUnSelected
        case icCheck
        case icBackWhite
        case icRelax
        case icPauseVideo
        case icPlayVideo
        case icPlay
        case icLoading
		case icClose
		case icPlayPractice
		case icPausePractice
        case icPerson
        case icBackWhiteBG
        case icEditBlack
        case icMusicNote
        case icCancelCircle
        case icInfo
        case icLogout
        case icPolicy
        case icVersion
        case icArrowWhite
        case icSupport
        case icPersonCircle
        case icCameraGray
		case icMusicNoteCicle
		case icMusicNoteAnimation
		case icStarResultInactive
		case icStarResultActive
		case icPracticeMusicLock
		case icPracticeMusic
        // Image
        case imgSplash
        case Perform1
        case Perform2
        case Perform3
        case Perform4
        case Perform5
        case Perform6
        case onboardingImg
        case onboardingImg2
        case DogiongImg
        case DogiongExample
        case icMeasuring
        case icStartMeasure
        case PopupBackGround
        case imgPlaceHolder
        case icConclude
        case icPauseRecord
        case icPlayRecord
        case icRestart
        case icStarScoreActive
        case icStarScoreInactive
        case icStarScoreLocked
        case imgPerformBackground
        case practiceScoreBG
		case practiceIntro1
        case practiceIntro2
        case practiceIntro3
        case practiceIntro4
        case practiceIntro5
        case practiceIntro6
        case practiceIntro7
        case practiceIntro8
        case practiceIntro9
        case practiceIntro10
        case practiceBackgroundResult
        case icExit
        case scoreEffectBg
        case icLockWhite
        case icAppIconRound

        var uiImage: UIImage? {
            return UIImage(named: self.desc)
        }
        
        var image: Image {
            return Image(self.desc)
        }
        
        var medalCollectionImage: some View {
            Image(self.desc)
                .resizable()
                .scaledToFit()
                .frame(width: 96.w, height: 96.w)
        }
        
        static func practiceIntro(id: Int) -> CustomImage? {
            let practiceIntroMap: [Int: CustomImage] = [
                1: .practiceIntro1,
                2: .practiceIntro2,
                3: .practiceIntro3,
                4: .practiceIntro4,
                5: .practiceIntro5,
                6: .practiceIntro6,
                7: .practiceIntro7,
                8: .practiceIntro8,
                9: .practiceIntro9,
                10: .practiceIntro10
            ]
            return practiceIntroMap[id]
        }
    }
    
    enum SysImage: String {
        case icSysCamera = "camera.fill"
        case icSysRightArrow = "chevron.right"
        case icSysPerson = "person.fill"
        case icSysEmail = "envelope.fill"
        case icSysPass = "lock.fill"
        case icSysBirth = "calendar.circle.fill"
        case icSysEyeSlash = "eye.slash.fill"
        case icSysEye = "eye.fill"
        case icSysBack = "arrow.backward"
        case icSysCalendar = "calendar"
        case icSysChart = "chart.bar.fill"
        case icSysBell = "bell.fill"
        case icSysSetting = "gearshape.fill"
        case icSysDownArrow = "arrowtriangle.down.fill"
        
        var desc: String {
            return rawValue
        }
        
        func toUIImage() -> UIImage? {
            return UIImage(systemName: self.desc)
        }
    }
}
