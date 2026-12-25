//
//  HandoffView.swift
//  TensorPassIOSDemo
//
//  Created by Uziel Sabalza on 25/12/26.
//

import SwiftUI

struct HandoffView: View {
    @State private var viewModel = HandoffViewModel()
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        
        NavigationStack {
            VStack(spacing: 0) {
                configurationPanel
                
                Divider()
                
                EmbeddedWebPreview(
                    htmlContent: viewModel.simulatedWebHTML, onLinkTapped: { interceptedURL in
                        viewModel.handleInterceptedURL(interceptedURL)
                    }
                ).frame(maxWidth: .infinity, maxHeight: .infinity)
                
                Divider()
                
                bottomActionBar
                
            }
            .navigationTitle("TensorPass iOS Handoff")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Handoff URL Ready!",
                   isPresented: $viewModel.showingPreview,
                   presenting: viewModel.lastGeneratedURL) { targetURL in
                Button("Open with System") {
                    openURL(targetURL)
                }
                Button("Copy URL") {
                    UIPasteboard.general.string = targetURL.absoluteString
                }
                Button("Close", role: .cancel) {
                    
                }
            } message: { targetURL in
                Text(targetURL.absoluteString)
            }
        }
        
    }
}

extension HandoffView {
    private var configurationPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Target Site URL", text: $viewModel.targetURLString)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            
            TextField("Draft question (carried in Safari fragment)", text: $viewModel.draftQuestion)
                .textFieldStyle(.roundedBorder)
            
            HStack {
                Label("\(viewModel.draftByteCount) / 4.096 bytes", systemImage: viewModel.isDraftWithinLimit ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(viewModel.isDraftWithinLimit ? .secondary : Color.orange)
                
                Spacer()
                
                if !viewModel.isDraftWithinLimit {
                    Text("Draft ommited on handoff!")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            
        }
        .padding()
        .background(Color(.secondarySystemBackground))
    }
    
    private var bottomActionBar: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.triggerSafariHandoff()
            } label: {
                Label("Open in Safari", systemImage: "safari")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.isValidTargetURL)
            
            Button {
                viewModel.triggerTensorPassAppHandoff()
            } label: {
                Label("TensorPass App", systemImage: "arrow.up.forward.app")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.isValidTargetURL)
        }
        .padding()
        .background(Color(.systemBackground))
    }
}
