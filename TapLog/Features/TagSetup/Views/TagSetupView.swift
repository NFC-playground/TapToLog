//
//  TagSetupView.swift
//  TapLog
//
//  Created by Elissa Alarmani on 10/21/26.
//

import SwiftUI

struct TagSetupView: View {
    @State private var scanner = NFCSpikeScanner()   // SPIKE – delete later
    @State private var lastResult = "No scan yet"     // SPIKE – delete later
    @State private var isAddingTag = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text(lastResult)
                    .multilineTextAlignment(.center)
                    .padding()

                Button("Scan tag (spike)") {
                    scanner.onResult = { lastResult = $0 }
                    scanner.begin()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Add a tag") {
                    isAddingTag = true
                }
            }
            .navigationTitle("NFC Tags")
            .sheet(isPresented: $isAddingTag){
                AddTagView()
            }
        }
    }
}

#Preview {
    TagSetupView()
}
