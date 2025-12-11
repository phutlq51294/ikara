//
//  ExampleDTO+Mapping.swift
//  IKara
//
//  Created by Lê Đức Nghĩa on 29/12/2024.
//

import Foundation

// MARK: - Data Transfer Object
struct ExamplesResponseDTO: Codable {
    private enum CodingKeys: String, CodingKey {
        case page
        case totalPages = "total_pages"
        case examples = "results"
    }
    let page: Int
    let totalPages: Int
    let examples: [ExampleDTO]
}

extension ExamplesResponseDTO {
    struct ExampleDTO: Codable {
        private enum CodingKeys: String, CodingKey {
            case id
            case name
        }
        let id: String?
        let name: String?
    }
}

// MARK: - Mappings to Domain
extension ExamplesResponseDTO {
    func toDomain() -> ExamplesPage {
        return .init(
            page: page,
            totalPages: totalPages,
            examples: examples.map { $0.toDomain() }
        )
    }
}

extension ExamplesResponseDTO.ExampleDTO {
    func toDomain() -> Example {
        return .init(id: id ?? "", name: name ?? "")
    }
}
