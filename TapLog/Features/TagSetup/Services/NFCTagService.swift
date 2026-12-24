//
//  NFCTagService.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/22/26.
//

import Foundation
import Supabase

@MainActor
class NFCTagService: ObservableObject {
    private let client: SupabaseClient
    
    init(client: SupabaseClient =
         SupabaseManager.shared.client) {
        self.client = client
    }
    // create tag
    func createNewTag(_ newTag: NewNFCTag) async throws
    -> NFCTagDTO {
        try await client
            .from("nfc_tags")
            .insert(newTag)
            .select()
            .single()
            .execute()
            .value // decode json reply to the swift type - type inference
        
    }
    // get all the tags that the user has
    func fetchTags(userId: UUID) async throws -> [NFCTagDTO] {
        try await client
            .from("nfc_tags")
            .select()
            .eq("user_id", value: userId.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
        
    }
}
