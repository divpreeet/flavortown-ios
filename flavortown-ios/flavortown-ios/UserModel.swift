//
//  UserModel.swift
//  flavortown-ios
//
//  Created by divpreet singh on 27/12/2025.
//

import Foundation

@MainActor
final class UserModel: ObservableObject {
    @Published var summary: Summary?
    @Published var detail: UserDetail?
    @Published var isLoading = false
    @Published var error: String?

    func loadUser(api: API, displayName: String) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        let needle = displayName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else {
            error = "no display name"
            return
        }

        do {
            var pageNum: Int? = 1
            var found: Summary?
            
            while let p = pageNum {
                let res: UsersPage = try await api.get(
                    "/api/v1/users",
                    queryItems: [URLQueryItem(name: "page", value: String(p))]
                )
                
                found = res.users.first(where: {
                    ($0.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == needle
                }) ?? res.users.first(where: {
                    $0.slackId.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == needle
                })
                
                if found != nil {
                    break
                }
                pageNum = res.pagination.nextPage
            }
            
            guard let match = found else {
                error = "couldn't find user \(displayName)"
                return
            }

            summary = match
            let user: UserDetail = try await api.get("/api/v1/users/\(match.id)")
            detail = user
        } catch {
            self.error = error.localizedDescription
        }
    }
}
