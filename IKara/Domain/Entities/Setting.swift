//
//  Untitled.swift
//  IKara
//
//  Created by phutlq on 9/12/25.
//

struct Setting: Codable {
    let publishInfo: PublishInfo?
    let version: Version?
}

struct PublishInfo: Codable {
    let date: String?
    let isV1Published: Bool?
    let message: String?
}

struct Version: Codable {
    let currentVersion: String?
    let storeUrl: String?
}
