//
//  URLBuilder.swift
//  TensorPassIOSDemo
//
//  Created by Uziel Sabalza on 25/12/26.
//

import Foundation

struct URLBuilder: Sendable {
    static let maxDraftBytes = 4096

    func isValidTargetURL(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = url.scheme?.lowercased(),
              (scheme == "https" || scheme == "http"),
              let host = url.host,
              !host.isEmpty else {
            return false
        }
        return true
    }

    func encodedDraftByteCount(for draft: String) -> Int {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? trimmed
        return encoded.utf8.count
    }

    func buildPayload(
        targetURLString: String,
        draftQuestion: String,
        destination: HandoffDestination
    ) -> HandoffPayload? {
        let cleanTarget = targetURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidTargetURL(cleanTarget),
              let baseURL = URL(string: cleanTarget) else {
            return nil
        }

        let byteCount = encodedDraftByteCount(for: draftQuestion)

        switch destination {
        case .safari:
            return buildSafariPayload(
                baseURL: baseURL,
                draftQuestion: draftQuestion,
                byteCount: byteCount
            )
        case .tensorPassApp:
            return buildAppPayload(
                cleanTarget: cleanTarget,
                byteCount: byteCount
            )
        }
    }

    private func buildSafariPayload(
        baseURL: URL,
        draftQuestion: String,
        byteCount: Int
    ) -> HandoffPayload? {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            return nil
        }

        components.scheme = "x-safari-https"

        let trimmedDraft = draftQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        let canAttachDraft = components.fragment == nil
            && !trimmedDraft.isEmpty
            && byteCount <= Self.maxDraftBytes

        if canAttachDraft {
            components.fragment = "aiconnect-draft=\(trimmedDraft)"
        }

        guard let finalURL = components.url else { return nil }

        return HandoffPayload(
            destination: .safari,
            resolvedURL: finalURL,
            draftIncluded: canAttachDraft,
            draftByteCount: byteCount
        )
    }

    private func buildAppPayload(
        cleanTarget: String,
        byteCount: Int
    ) -> HandoffPayload? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "tensorpass.app"
        components.path = "/open"
        components.queryItems = [URLQueryItem(name: "url", value: cleanTarget)]

        guard let finalURL = components.url else { return nil }

        return HandoffPayload(
            destination: .tensorPassApp,
            resolvedURL: finalURL,
            draftIncluded: false,
            draftByteCount: byteCount
        )
    }
}
