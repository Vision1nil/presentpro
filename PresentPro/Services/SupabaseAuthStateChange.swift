//
//  SupabaseAuthStateChange.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import Foundation

struct SupabaseAuthStateChange: Sendable {
    let event: SupabaseAuthChangeEvent
    let sessionPresent: Bool
}

