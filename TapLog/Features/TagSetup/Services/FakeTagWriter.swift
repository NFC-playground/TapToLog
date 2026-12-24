//
//  FakeTagWriter.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/24/26.
//

import Foundation

// pretends to write to a sticker for simulator and previews
struct FakeTagWriter: TagWriter {
    func write(tagId: UUID) async throws {
        try await Task.sleep (for: .seconds(1))
        print("Pretending to write \(tagId)")
    }
}
