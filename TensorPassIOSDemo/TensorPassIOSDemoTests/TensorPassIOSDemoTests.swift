//
//  TensorPassIOSDemoTests.swift
//  TensorPassIOSDemoTests
//
//  Created by Uziel Sabalza on 25/12/26.
//

import Foundation
import Testing
@testable import TensorPassIOSDemo

@Suite("TensorPass URL Builder & Handoff Protocol Tests")
struct TensorPassURLBuilderTests {
    let builder = URLBuilder()
    
    @Test("Builds valid x-safari-https URL with encoded draft fragment")
    func validSafariHandoffWithDraft() throws {
        let payload = try #require(
            builder.buildPayload(
                targetURLString: "https://tensorpass.app",
                draftQuestion: "How does MCP work?",
                destination: .safari
            )
        )
        
        #expect(payload.destination == .safari)
        #expect(payload.draftIncluded == true)
        #expect(payload.resolvedURL.scheme == "x-safari-https")
        #expect(payload.resolvedURL.fragment == "aiconnect-draft=How%20does%20MCP%20work?")
    }
    
    @Test("Omits draft when target URL already contains a fragment")
    func omitsDraftWhenFragmentExists() throws {
        let payload = try #require(
            builder.buildPayload(
                targetURLString: "https://tensorpass.app#install",
                draftQuestion: "Test question",
                destination: .safari
            )
        )
        
        #expect(payload.draftIncluded == false)
        #expect(payload.resolvedURL.fragment == "install")
    }
    
    @Test("Omits draft when encoded payload exceeds 4,096 bytes")
    func omitsDraftOverByteLimit() throws {
        let oversizedDraft = String(repeating: "a", count: 4100)
        let payload = try #require(
            builder.buildPayload(
                targetURLString: "https://tensorpass.app",
                draftQuestion: oversizedDraft,
                destination: .safari
            )
        )
        
        #expect(payload.draftIncluded == false)
        #expect(payload.draftByteCount > URLBuilder.maxDraftBytes)
        #expect(payload.resolvedURL.fragment == nil)
    }
    
    @Test("Builds clean TensorPass App handoff URL without leaking draft in query")
    func validTensorPassAppHandoff() throws {
        let payload = try #require(
            builder.buildPayload(
                targetURLString: "https://example.com",
                draftQuestion: "Private question that must not leak",
                destination: .tensorPassApp
            )
        )
        
        let components = try #require(URLComponents(url: payload.resolvedURL, resolvingAgainstBaseURL: false))
        
        #expect(payload.destination == .tensorPassApp)
        #expect(payload.draftIncluded == false)
        #expect(components.scheme == "https")
        #expect(components.host == "tensorpass.app")
        #expect(components.path == "/open")
        #expect(components.queryItems == [URLQueryItem(name: "url", value: "https://example.com")])
    }
    
    @Test("Rejects malformed or non-HTTP URLs", arguments: ["", "ftp://example.com", "not-a-url", "https://"])
    func rejectsInvalidURLs(invalidInput: String) {
        #expect(builder.isValidTargetURL(invalidInput) == false)
        #expect(
            builder.buildPayload(
                targetURLString: invalidInput,
                draftQuestion: "Hello",
                destination: .safari
            ) == nil
        )
    }
}

