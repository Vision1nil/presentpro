//
//  AppConfig.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

enum AppConfig {
    nonisolated private static func cleaned(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count >= 2, trimmed.hasPrefix("\""), trimmed.hasSuffix("\"") {
            return String(trimmed.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if trimmed.count >= 2, trimmed.hasPrefix("'"), trimmed.hasSuffix("'") {
            return String(trimmed.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return trimmed
    }

    nonisolated static var supabaseURL: URL {
        guard let rawString = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String else {
            fatalError("Missing SUPABASE_URL. Ensure `PresentPro/PresentPro-Info.plist` is used and `PresentPro/Config/Secrets.xcconfig` sets SUPABASE_URL (use https:$(PP_SLASH)$(PP_SLASH)... to avoid `//` comments in .xcconfig).")
        }

        let urlString = cleaned(rawString)
        guard !urlString.isEmpty else {
            fatalError("SUPABASE_URL is empty. Check PresentPro/Config/Secrets.xcconfig and ensure SUPABASE_URL is set (no quotes).")
        }

        guard let url = URL(string: urlString) else {
            fatalError("Invalid SUPABASE_URL: '\(urlString)'. Check PresentPro/Config/Secrets.xcconfig and ensure SUPABASE_URL is set (no quotes).")
        }

        return url
    }

    nonisolated static var supabaseKey: String {
        if let publishableRaw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_PUBLISHABLE_KEY") as? String {
            let publishable = cleaned(publishableRaw)
            if !publishable.isEmpty {
                return publishable
            }
        }

        if let legacyAnonRaw = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String {
            let legacyAnon = cleaned(legacyAnonRaw)
            if !legacyAnon.isEmpty {
                return legacyAnon
            }
        }

        fatalError("Missing SUPABASE_PUBLISHABLE_KEY (preferred) or SUPABASE_ANON_KEY. Create PresentPro/Config/Secrets.xcconfig and set one of these keys.")
    }
}
