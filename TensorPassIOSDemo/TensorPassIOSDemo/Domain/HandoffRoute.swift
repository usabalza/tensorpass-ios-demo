//
//  HandoffRoute.swift
//  TensorPassIOSDemo
//
//  Created by Uziel Sabalza on 25/12/26.
//

import Foundation

enum HandoffDestination: String, CaseIterable, Identifiable, Sendable {
    case safari
    case tensorPassApp
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .safari: "Safari (with extension)"
        case .tensorPassApp: "TensorPass In-App Browser"
        }
    }
}

struct HandoffPayload: Equatable, Sendable {
    let destination: HandoffDestination
    let resolvedURL: URL
    let draftIncluded: Bool
    let draftByteCount: Int
}
