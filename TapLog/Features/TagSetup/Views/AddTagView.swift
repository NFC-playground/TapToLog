//
//  AddTagView.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/24/26.
//


import SwiftUI
// Here we are building the screen where users can register the NFC tag that
// they are going to use with the app

struct AddTagView: View {
    
    @EnvironmentObject var authManager: AuthManager
    private let tagService = NFCTagService()
    
    var writer: TagWriter = FakeTagWriter()
    @State private var showWriteError = false
    // closes the screen we are on (here, the sheet)
    @Environment(\.dismiss) private var dismiss
    // state is property wrapper that lets view own and mutate state
    // the view automatically rereneders when that value changes
    @State private var name = ""
    
    // every time that something reads trimmedName this runs
    // this is a computed property
    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Tag Name", text: $name)
                Button ("Add tag") {
                    Task {
                        await addTag(named: trimmedName)
                    }
                }
                .disabled(trimmedName.isEmpty)
            }
            .navigationTitle("New Tag")
            .alert("Failed to write to tag", isPresented: $showWriteError) {
                Button("OK", role: .cancel){ }
            } message: {
                Text("Hold your iPhone close to the sticker to try again")
            }
            
        }
    }
    
    private func addTag (named name: String) async {
        // stop here if nobody is signed in
        guard let userId = authManager.currentUserId else { return }
        let tagId = UUID()
        print("Writing ")
        do {
            try await writer.write(tagId: tagId)
            // only reached if the sticker write succeeded
            let newTag = NewNFCTag(
                id: tagId,
                name: name,
                userId: userId,
                defaultActivityId: nil
            )
            let savedTag = try await tagService.createNewTag(newTag)
            print("Saved \(savedTag.name)")
            dismiss()
        } catch {
           print("Could not add the tag: \(error)")
            showWriteError = true
        }
    }
}

#Preview("Success") {
    AddTagView(writer: FakeTagWriter())
        .environmentObject(AuthManager())
}

#Preview("Failure") {
    AddTagView(writer: FailingTagWriter())
        .environmentObject(AuthManager())
}
