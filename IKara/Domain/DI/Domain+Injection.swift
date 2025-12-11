//
//  Domain+Injection.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation

extension Resolver {
    static func registerDomain() {
        register { ExampleUsecaseImpl() as ExampleUsecase }
        register {
            SocialLoginUsecaseImpl() as SocialLoginUsecase
        }
        register {
            ProfileUsecaseImpl() as ProfileUsecase
        }
        register {
            LessonUsecaseImpl() as LessonUsecase
        }
        register {
            BreathUsecaseImpl() as BreathUsecase
        }
        register {
            PerformUsecaseImpl() as PerformUsecase
        }
        register {
            RhythmUsecaseImpl() as RhythmUsecase
        }
		register {
			PracticeUsecaseImpl() as PracticeUsecase
		}
        
        register {
            HomeUsecaseImpl() as HomeUsecase
        }
    }
}
