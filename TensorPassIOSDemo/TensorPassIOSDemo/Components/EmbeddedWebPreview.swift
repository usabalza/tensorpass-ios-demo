//
//  EmbeddedWebPreview.swift
//  TensorPassIOSDemo
//
//  Created by Uziel Sabalza on 25/12/26.
//

import SwiftUI
import WebKit

@MainActor
struct EmbeddedWebPreview: UIViewRepresentable {
    let url: URL?
    let htmlContent: String?
    let onLinkTapped: (URL) -> Void
    
    init(url: URL? = nil, htmlContent: String? = nil, onLinkTapped: @escaping (URL) -> Void) {
        self.url = url
        self.htmlContent = htmlContent
        self.onLinkTapped = onLinkTapped
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onLinkTapped: onLinkTapped)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if let htmlContent {
            if context.coordinator.lastLoadedContent != htmlContent {
                context.coordinator.lastLoadedContent = htmlContent
                webView.loadHTMLString(htmlContent, baseURL: URL(string: ""))
            }
            return
        }
        
        if let url, webView.url != url {
            webView.load(URLRequest(url: url))
        }
    }
    
    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        var lastLoadedContent: String?
        private let onLinkTapped: (URL) -> Void
        
        init(onLinkTapped: @escaping (URL) -> Void) {
            self.onLinkTapped = onLinkTapped
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
            guard let targetURL = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            
            let isSafariHandoff = targetURL.scheme == "x-safari-https"
            let isTensorPassHandoff = targetURL.host == "tensorpass.app" && targetURL.path == "/open"
            
            if isSafariHandoff || isTensorPassHandoff {
                onLinkTapped(targetURL)
                decisionHandler(.cancel)
                return
            }
            
            decisionHandler(.allow)
        }
    }
    
}
