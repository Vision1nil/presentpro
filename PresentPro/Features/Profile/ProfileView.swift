//
//  ProfileView.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/16/26.
//

import SwiftUI

struct ProfileView: View {
    let profile: UserProfile

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                detailsCard
                footerCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                Circle()
                    .fill(PresentProTheme.Colors.surfaceStrong)
                    .frame(width: 64, height: 64)
                Text(String(profile.displayName.prefix(1)).uppercased())
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }
            .overlay(
                Circle()
                    .stroke(PresentProTheme.Colors.accent.opacity(0.35), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.displayName)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text(profile.email ?? "Signed in")
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Account details")
                .font(.system(.headline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)

            VStack(spacing: 10) {
                ProfileRowView(label: "First name", value: profile.firstName ?? "Not set")
                ProfileRowView(label: "Last name", value: profile.lastName ?? "Not set")
                ProfileRowView(label: "Date of birth", value: dateOfBirthText)
                ProfileRowView(label: "Role", value: profile.role.rawValue)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var footerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "lock.shield")
                    .foregroundStyle(PresentProTheme.Colors.accent)
                Text("Privacy-first by default")
                    .font(.system(.headline, design: .rounded).weight(.semibold))
                    .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }

            Text("Practice analysis runs on-device. We’ll add profile editing and more settings once the coaching flow is fully shipped.")
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PresentProTheme.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PresentProTheme.Colors.textPrimary.opacity(0.10), lineWidth: 1)
        )
    }

    private var dateOfBirthText: String {
        guard let date = profile.dateOfBirth else { return "Not set" }
        return dateFormatter.string(from: date)
    }
}

private struct ProfileRowView: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)
                .frame(width: 110, alignment: .leading)

            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
        .accessibilityValue(value)
    }
}

#Preview {
    ZStack {
        UserShellBackgroundView()
        ProfileView(profile: UserProfile(id: UUID(),
                                         email: "test@example.com",
                                         firstName: "Harshit",
                                         lastName: "Agrawal",
                                         dateOfBirth: Date(),
                                         role: .user))
    }
}
