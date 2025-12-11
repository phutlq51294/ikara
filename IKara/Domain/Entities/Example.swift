//
//  Example.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation

struct Example: Equatable {
    let id: String
    let name: String
}

struct ExamplesPage: Equatable {
    let page: Int
    let totalPages: Int
    let examples: [Example]
}
