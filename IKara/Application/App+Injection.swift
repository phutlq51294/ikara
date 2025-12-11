//
//  App+Injection.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 30/12/2024.
//

import Foundation

extension Resolver: ResolverRegistering {
    public static func registerAllServices() {
        registerDomain()
        registerData()
    }
}
