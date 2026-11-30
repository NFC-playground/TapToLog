//
//  EditProfileView.swift
//  TapLog
//

import SwiftUI

/// Lets the user change their display name and username.
struct EditProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @StateObject private var userService = UserService()

    @State private var profile: UserDTO?
    @State private var name = ""
    @State private var username = ""
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var saved = false

    var body: some View {
        Form {
            Section {
                TextField("Display Name", text: $name)
                    .textContentType(.name)
            } header: {
                Text("Display Name")
            }

            Section {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("Username")
            } footer: {
                Text(usernameFooter)
                    .foregroundStyle(usernameIsInvalid ? .red : .secondary)
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .disabled(isLoading)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    Task { await save() }
                }
                .disabled(!canSave)
            }
        }
        .task { await load() }
        .alert("Profile Saved", isPresented: $saved) {
            Button("OK") { }
        }
    }

    // MARK: - Validation

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedUsername: String {
        username.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Existing users may leave the username empty until they want one;
    /// once set, it can only be changed, not cleared.
    private var usernameIsInvalid: Bool {
        if trimmedUsername.isEmpty { return profile?.username != nil }
        return Username.validationMessage(for: trimmedUsername) != nil
    }

    private var usernameFooter: String {
        if trimmedUsername.isEmpty && profile?.username == nil {
            return "Optional for now. Friends will find you by your username: 3–20 characters, letters, numbers, and underscores."
        }
        return Username.validationMessage(for: trimmedUsername)
            ?? "3–20 characters, letters, numbers, and underscores. Not case-sensitive."
    }

    private var hasChanges: Bool {
        trimmedName != (profile?.name ?? "") || trimmedUsername != (profile?.username ?? "")
    }

    private var canSave: Bool {
        profile != nil && !isSaving && hasChanges && !trimmedName.isEmpty && !usernameIsInvalid
    }

    // MARK: - Actions

    private func load() async {
        defer { isLoading = false }
        guard let userId = authManager.currentUserId else { return }
        do {
            guard let fetched = try await userService.fetchUser(id: userId) else {
                errorMessage = "Couldn't find your profile."
                return
            }
            apply(fetched)
        } catch {
            errorMessage = "Couldn't load your profile: \(error.localizedDescription)"
        }
    }

    private func save() async {
        guard let userId = authManager.currentUserId else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let updated = try await userService.updateProfile(
                userId: userId,
                name: trimmedName,
                username: trimmedUsername.isEmpty ? nil : trimmedUsername
            )
            apply(updated)
            saved = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func apply(_ fetched: UserDTO) {
        profile = fetched
        name = fetched.name
        username = fetched.username ?? ""
    }
}

#Preview {
    NavigationStack {
        EditProfileView()
            .environmentObject(AuthManager())
    }
}
