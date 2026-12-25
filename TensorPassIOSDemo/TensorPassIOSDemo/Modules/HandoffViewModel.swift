//
//  HandoffViewModel.swift
//  TensorPassIOSDemo
//
//  Created by Uziel Sabalza on 25/12/26.
//

import Foundation
import Observation

@Observable
final class HandoffViewModel {
    var targetURLString = "https://tensorpass.app"
    var draftQuestion = "How does MCP tool discovery work?"
    var lastGeneratedURL: URL?
    var showingPreview: Bool = false
    
    private let urlBuilder: URLBuilder
    
    init(urlBuilder: URLBuilder = URLBuilder()) {
        self.urlBuilder = urlBuilder
    }
    
    var isValidTargetURL: Bool {
        guard let url = URL(string: targetURLString),
              let scheme = url.scheme?.lowercased(),
              (scheme == "https" || scheme == "http"),
              url.host != nil else {
            return false
        }
        return true
    }
    
    var draftByteCount: Int {
        let encoded = draftQuestion.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""
        return encoded.utf8.count
    }
    
    var isDraftWithinLimit: Bool {
        draftByteCount <= URLBuilder.maxDraftBytes
    }
    
    var simulatedWebHTML: String {
        let safariURL = urlBuilder.buildPayload(
            targetURLString: targetURLString,
            draftQuestion: draftQuestion,
            destination: .safari
        )?.resolvedURL.absoluteString ?? "#"
        
        let appURL = urlBuilder.buildPayload(
            targetURLString: targetURLString,
            draftQuestion: draftQuestion,
            destination: .tensorPassApp
        )?.resolvedURL.absoluteString ?? "#"
        
        return """
                <!doctype html>
                <html>
                <head>
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <style>
                        body { font-family: -apple-system, sans-serif; padding: 20px; background: #f8fafc; color: #0f172a; }
                        .card { background: white; padding: 18px; border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }
                        .badge { display: inline-block; background: #e0f2fe; color: #0369a1; padding: 4px 10px; border-radius: 99px; font-size: 12px; font-weight: 600; }
                        .btn { display: block; text-align: center; padding: 12px; border-radius: 8px; text-decoration: none; font-weight: 600; margin-top: 10px; }
                        .btn-primary { background: #0284c7; color: white; }
                        .btn-secondary { background: #e2e8f0; color: #1e293b; }
                    </style>
                </head>
                <body>
                    <div class="card">
                        <span class="badge">WKWebView Context (No window.aiwallet)</span>
                        <h3>AI Connect Fallback</h3>
                        <p style="font-size: 14px; color: #475569;">
                            Embedded web views cannot run browser extensions directly. Hand off the session to Safari or the TensorPass app:
                        </p>
                        <a class="btn btn-primary" href="\(safariURL)">Open in Safari (with Draft)</a>
                        <a class="btn btn-secondary" href="\(appURL)">Open in TensorPass App</a>
                    </div>
                </body>
                </html>
                """
    }
    
    func triggerSafariHandoff() {
            guard let payload = urlBuilder.buildPayload(
                targetURLString: targetURLString,
                draftQuestion: draftQuestion,
                destination: .safari
            ) else { return }

            lastGeneratedURL = payload.resolvedURL
            showingPreview = true
        }

        func triggerTensorPassAppHandoff() {
            guard let payload = urlBuilder.buildPayload(
                targetURLString: targetURLString,
                draftQuestion: draftQuestion,
                destination: .tensorPassApp
            ) else { return }

            lastGeneratedURL = payload.resolvedURL
            showingPreview = true
        }

        func handleInterceptedURL(_ url: URL) {
            lastGeneratedURL = url
            showingPreview = true
        }
}
