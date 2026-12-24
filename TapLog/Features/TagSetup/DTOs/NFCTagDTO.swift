//
//  NFCTagDTO.swift
//  TapLog
//
//  Created by Sheena Kaw on 11/4/26.
//

import Foundation

struct NFCTagDTO: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let createdAt: Date
    let userId: UUID
    let defaultActivityId: UUID?
    
    // Optional: embedded objects when doing joins
    var defaultActivity: ActivityDTO?
    
    // coding keys are an enum that translate between swift names and json names
    //
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case createdAt = "created_at"
        case userId = "user_id"
        case defaultActivityId = "default_activity_id"
        case defaultActivity = "default_activity"
    }
}
