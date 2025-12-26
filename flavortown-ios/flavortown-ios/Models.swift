//
//  Models.swift
//  flavortown-ios
//
//  Created by divpreet singh on 26/12/2025.
//

import Foundation

struct UsersPage: Codable {
    let users: [Summary]
    let pagination: Pagination
}

struct Pagination: Codable {
    let currentPage: Int
    let totalPages: Int
    let totalCount: Int
    let nextPage: Int?
}

struct Summary: Codable, Identifiable, Hashable {
    let id: Int
    let slackId: String
    let displayName: String?
    let avatar: String?
    let projectIds: [Int]
    let cookies: Int?
}

struct UserDetail: Codable {
    let id: Int
    let slackId: String
    let displayName: String?
    let avatar: String?
    let projectIds: [Int]
    let likeCount: Int
    let devlogSecondsTotal: Int
    let devlogSecondsToday: Int
    let cookies: Int?
    let voteCount: Int?
}
