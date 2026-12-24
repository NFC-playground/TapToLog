//
//  NewNFCTag.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/22/26.
//

import Foundation

// only used for inserting a new tag
// db fills out the created_at
// id exists because the app generates it first so it can write it onto the sticker

struct NewNFCTag: Encodable {
    let id: UUID
    let name: String
    let userId: UUID
    let defaultActivityId: UUID?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case userId = "user_id"
        case defaultActivityId = "default_activity_id"
    }
}
