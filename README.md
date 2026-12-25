# TensorPass iOS Handoff Demo

A lightweight, native iOS proof-of-concept built with **SwiftUI** and **Strict Concurrency** demonstrating how embedded web views (`WKWebView`) handle session handoffs to **Safari** or the **TensorPass iOS App** according to the [TensorPass AI Connect](https://github.com) iOS specification.

## Overview

When a website embedding `@tensorpass/aiconnect` runs inside an in-app browser or `WKWebView`, browser extensions (`window.aiwallet`) are unavailable. This demo implements the native iOS routing and deep-link interception layer required to seamlessly transition the user out of an embedded web context without losing their prompt draft or leaking sensitive query parameters.

### Key Protocol Rules Implemented

* **Safari Extension Handoff (`x-safari-https://`):** Converts target `https` URLs into the iOS 17+ Safari handoff scheme and attaches the user's typed question via the `#aiconnect-draft=` URL fragment (keeping it strictly client-side).
* **4,096-Byte Fragment Guard:** Monitors the UTF-8 byte size of the encoded draft in real time and automatically omits the fragment if it exceeds the 4,096-byte threshold or if the target URL already contains an existing fragment.
* **TensorPass App Browser Fallback (`https://tensorpass.app`):** Generates clean deep links for third-party browsers/web views without leaking draft questions in query strings.
* **WebView Navigation Interception:** Uses a `WKNavigationDelegate` coordinator inside `UIViewRepresentable` to intercept handoff links triggered from web content and delegate them cleanly to SwiftUI's native `openURL` environment.

## Architecture & Tech Stack

* **UI Framework:** SwiftUI (`@Observable`, `@MainActor`, `NavigationStack`)
* **Architecture:** Clean MVVM with a decoupled, pure-Swift `Domain` layer (`Sendable` value types)
* **Concurrency:** Swift 6 Strict Concurrency ready
* **Web Interop:** `WebKit` (`WKWebView` + `WKNavigationDelegate` Coordinator)
* **Testing:** Modern **Swift Testing** (`@Suite`, `@Test`, `#expect`, `#require`)

### Project Structure

```text
TensorPassIOSDemo/
├── App/
│   └── TensorPassIOSApp.swift           # App entry point
├── Domain/
│   ├── HandoffRoute.swift               # Sendable destination & payload models
│   └── URLBuilder.swift                 # URL construction, encoding & 4,096-byte validation
├── Modules/
│   ├── HandoffViewModel.swift           # @Observable @MainActor state management
│   └── HandoffView.swift                # Main SwiftUI interface & native URL preview alert
├── Components/
│   └── EmbeddedWebPreview.swift         # UIViewRepresentable WKWebView wrapper
└── Tests/
    └── TensorPassIOSDemoTests.swift     # Unit test suite covering edge cases
```

## Getting Started

### Requirements

* Xcode 16+ / iOS 17.0+ SDK
* Zero third-party dependencies (100% native Apple frameworks)

### Running the App & Tests

1. Clone the repository:

```bash
git clone https://github.com/usabalza/tensorpass-ios-demo
```

2. Open the project in Xcode and run on any iOS Simulator (`Cmd + R`).
3. Run the Swift Testing unit test suite (`Cmd + U`) to verify URL encoding, fragment collision handling, and byte-limit enforcement.

## License

This project is licensed under the **Apache License 2.0**, matching the upstream `tensorpass/aiconnect` SDK.
