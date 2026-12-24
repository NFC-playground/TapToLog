//
//  FailingTagWriter.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/24/26.
//

import Foundation

struct FailingTagWriter: TagWriter {
    func write(tagId: UUID) async throws {
        try await Task.sleep(for: .seconds(1))
        throw URLError(.unknown)
    }
}
