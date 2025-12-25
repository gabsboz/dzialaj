//
//  Activity.swift
//  zadanie4
//
//  Created by plebs on 24/12/2025.
//

import Foundation

struct Activity: Identifiable, Codable {
    let id: UUID
    let date: Date
    let steps: Int
    let distance: Double
    let duration: Double
    let calories: Double

    init(date: Date,
         steps: Int,
         distance: Double,
         duration: Double,
         calories: Double) {
        self.id = UUID()
        self.date = date
        self.steps = steps
        self.distance = distance
        self.duration = duration
        self.calories = calories
    }
}

