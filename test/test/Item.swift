//
//  Item.swift
//  test
//
//  Created by I Gusti Ngurah Agung Widiaksa Putra on 23/07/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
