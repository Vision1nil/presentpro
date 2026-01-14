//
//  UserHomeView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct UserHomeView: View {
    let profile: UserProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hi \(profile.displayName)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))

                Text("Your account is set up. Coaching access is coming soon.")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(.secondary)
            }

            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.thinMaterial)
                .overlay(
                    VStack(alignment: .leading, spacing: 8) {
                        Label("What’s next", systemImage: "sparkles")
                            .font(.headline)
                        Text("We’ll unlock practice mode after the next rollout. For now, you can stay signed in and we’ll keep your profile ready for session history.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                )

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 22)
        .navigationTitle("Home")
    }
}

#Preview {
    NavigationStack {
        UserHomeView(profile: UserProfile(id: UUID(),
                                          email: "test@example.com",
                                          firstName: "Harshit",
                                          lastName: "Agrawal",
                                          dateOfBirth: nil,
                                          role: .user))
    }
}

