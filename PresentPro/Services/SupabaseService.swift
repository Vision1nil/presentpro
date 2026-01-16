//
//  SupabaseService.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation
import Supabase

actor SupabaseService: SupabaseServicing {
    private let client: SupabaseClient

    init(client: SupabaseClient = SupabaseClient(supabaseURL: AppConfig.supabaseURL,
                                                 supabaseKey: AppConfig.supabaseKey,
                                                 options: SupabaseClientOptions(auth: .init(emitLocalSessionAsInitialSession: true)))) {
        self.client = client
    }

    func authStateChanges() async -> AsyncStream<SupabaseAuthStateChange> {
        AsyncStream { continuation in
            Task {
                for await change in client.auth.authStateChanges {
                    continuation.yield(SupabaseAuthStateChange(event: map(event: change.event),
                                                               sessionPresent: change.session != nil,
                                                               sessionIsExpired: change.session?.isExpired ?? false))
                }
                continuation.finish()
            }
        }
    }

    func signIn(email: String, password: String) async throws {
        _ = try await client.auth.signIn(email: email, password: password)
    }

    func signUp(firstName: String,
                lastName: String,
                dateOfBirth: Date,
                email: String,
                password: String) async throws {
        let metadata: [String: AnyJSON] = [
            "first_name": .string(firstName),
            "last_name": .string(lastName),
            "date_of_birth": .string(DateOnly.format(dateOfBirth))
        ]

        _ = try await client.auth.signUp(email: email,
                                         password: password,
                                         data: metadata)
    }

    func signOut() async throws {
        try await client.auth.signOut()
    }

    func fetchCurrentUserProfile() async throws -> UserProfile {
        guard let userId = client.auth.currentUser?.id else {
            throw SupabaseServiceError.userSessionMissing
        }

        let record: ProfileRecord = try await client
            .from("profiles")
            .select("id,email,first_name,last_name,date_of_birth,role")
            .eq("id", value: userId)
            .single()
            .execute()
            .value

        return record.toUserProfile()
    }

    private func map(event: AuthChangeEvent) -> SupabaseAuthChangeEvent {
        switch event {
        case .initialSession:
            return .initialSession
        case .signedIn:
            return .signedIn
        case .signedOut:
            return .signedOut
        case .tokenRefreshed:
            return .tokenRefreshed
        case .userUpdated:
            return .userUpdated
        default:
            return .userUpdated
        }
    }
}
