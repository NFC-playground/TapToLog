//
//  TagWriter.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/24/26.
//

import Foundation


// Protocol is similar to a java interface
// defines the functions that a type promises to have

protocol TagWriter {
    func write(tagId: UUID) async throws
    
}
