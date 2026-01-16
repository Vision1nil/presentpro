//
//  AppSession.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Combine
import Foundation

@MainActor
final class AppSession: ObservableObject {
    private let supabaseService: SupabaseServicing
    private var authTask: Task<Void, Never>?

    enum State: Equatable {
        case loading
        case signedOut
        case signedIn(profile: UserProfile)
        case profileError(message: String)
    }

    @Published private(set) var state: State = .loading

    init(supabaseService: SupabaseServicing? = nil) {
        self.supabaseService = supabaseService ?? SupabaseService()
        listenForAuthChanges()
    }

    func signIn(email: String, password: String) async throws {
        try await supabaseService.signIn(email: email, password: password)
    }

    func signUp(firstName: String,
                lastName: String,
                dateOfBirth: Date,
                email: String,
                password: String) async throws {
        try await supabaseService.signUp(firstName: firstName,
                                         lastName: lastName,
                                         dateOfBirth: dateOfBirth,
                                         email: email,
                                         password: password)
    }

    func signOut() async {
        do {
            try await supabaseService.signOut()
        } catch {
            state = .signedOut
        }
    }

    func updateStateForSignedOut() {
        state = .signedOut
    }

    func retryProfileLoad() {
        authTask?.cancel()
        listenForAuthChanges()
    }

    private func listenForAuthChanges() {
        authTask?.cancel()
        authTask = Task { [weak self] in
            guard let self else { return }
            for await change in await supabaseService.authStateChanges() {
                await self.handleAuthChange(event: change.event,
                                            sessionPresent: change.sessionPresent,
                                            sessionIsExpired: change.sessionIsExpired)
            }
        }
    }

    private func handleAuthChange(event: SupabaseAuthChangeEvent,
                                  sessionPresent: Bool,
                                  sessionIsExpired: Bool) async {
        if sessionPresent, sessionIsExpired {
            state = .signedOut
            return
        }

        switch (event, sessionPresent) {
        case (_, false), (.signedOut, _):
            state = .signedOut
        case (.initialSession, true), (.signedIn, true), (.tokenRefreshed, true), (.userUpdated, true):
            await loadProfile()
        default:
            break
        }
    }

    private func loadProfile() async {
        do {
            let profile = try await supabaseService.fetchCurrentUserProfile()
            state = .signedIn(profile: profile)
        } catch {
            state = .profileError(message: "We couldn't load your profile. Please make sure the Supabase `profiles` table + trigger migration has been applied, then try again.")
        }
    }
}
