//
//  Username.swift
//  TapLog
//

import Foundation

/// Rules for usernames. The database enforces the same format and uniqueness
/// (see supabase/migrations/20261129_profile_usernames.sql); this gives friendly messages first.
enum Username {
    static let minLength = 3
    static let maxLength = 20

    /// A message describing what's wrong with `raw`, or nil if it's valid.
    static func validationMessage(for raw: String) -> String? {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.count < minLength || name.count > maxLength {
            return "Username must be \(minLength)–\(maxLength) characters."
        }
        let allowed = name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_") }
        if !allowed {
            return "Username can only use letters, numbers, and underscores."
        }
        return nil
    }
}

/// Errors from saving or checking profile details, with messages fit to show users.
enum ProfileError: LocalizedError {
    case usernameTaken

    var errorDescription: String? {
        switch self {
        case .usernameTaken:
            return "That username is already taken. Try another."
        }
    }
}
