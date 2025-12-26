//
//  HomeView.swift
//  flavortown-ios
//
//  Created by divpreet singh on 26/12/2025.
//

import SwiftUI

struct HomeView: View {
    let api: API
    let displayName: String
    let signOut: () -> Void

    @StateObject private var userModel = UserModel()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("flavortown")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Sign out") { signOut() }
                    }
                }
                .refreshable {
                    await userModel.loadUser(api: api, displayName: displayName)
                }
                .task {
                    await userModel.loadUser(api: api, displayName: displayName)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if userModel.isLoading && userModel.detail == nil {
            ProgressView("Loading your stats…")
                .padding()

        } else if let error = userModel.error {
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 32))
                    .foregroundStyle(.secondary)

                Text("Couldn’t load data")
                    .font(.headline)

                Text(error)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("Retry") {
                    Task { await userModel.loadUser(api: api, displayName: displayName) }
                }
                .padding(.top, 4)
            }
            .padding()

        } else if let detail = userModel.detail {
            List {
                Section() {
                    HStack(spacing: 12) {
                        AsyncImage(url: detail.avatar.flatMap(URL.init(string:))) { phase in
                            switch phase {
                            case .empty:
                                ProgressView().frame(width: 44, height: 44)
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 44, height: 44)
                                    .clipShape(Circle())
                            case .failure:
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundStyle(.secondary)
                            @unknown default:
                                EmptyView()
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(detail.displayName ?? detail.slackId)
                                .font(.headline)

                            Text(detail.slackId)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section(header: Text("Stats")) {
                    statRow("Cookies", value: detail.cookies.map(String.init) ?? "—")
                    statRow("Likes", value: String(detail.likeCount))
                    statRow("Votes", value: detail.voteCount.map(String.init) ?? "—")
                    statRow("Devlog today", value: formatSec(detail.devlogSecondsToday))
                    statRow("Devlog total", value: formatSec(detail.devlogSecondsTotal))
                }

                Section(header: Text("Projects")) {
                    statRow("Project count", value: String(detail.projectIds.count))
                }
            }

        } else {
            Text("No data yet")
                .foregroundStyle(.secondary)
                .padding()
        }
    }

    private func statRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
    }

    private func formatSec(_ seconds: Int) -> String {
        if seconds < 60 { return "\(seconds)s" }
        let minutes = seconds / 60
        let rem = seconds % 60
        if minutes < 60 { return "\(minutes)m \(rem)s" }
        let hours = minutes / 60
        let minRem = minutes % 60
        return "\(hours)h \(minRem)m"
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(api: API(apiKey: "preview-key"), displayName: "divpreeet", signOut: {})
    }
}
