//
//  Data+Injection.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation

extension Resolver {
    static func registerData() {
        register { FirebaseDatabaseServiceImpl() as FirebaseDatabaseService }
        register { NetworkService() }
        register { ExampleRepositoryImpl() as ExampleRepository }
        register { ExampleRepositoryImpl() as ExampleRepository }
        register { SocialLoginRepositoryImpl() as SocialLoginRepository }
        register { ProfileRepositoryImpl() as ProfileRepository }
        register { LessonRepositoryImpl() as LessonRepository }
        register { BreathRepositoryImpl() as BreathRepository }
        register { PerformanceRepositoryImpl() as PerformanceRepository }
        register { RhythmRepositoryImpl() as RhythmRepository }
        register { PracticeRepositoryImpl() as PracticeRepository }
		register { HomeRepositoryImpl() as HomeRepository }
    }
}
