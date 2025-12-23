//
//  ContentView.swift
//  SceneDescriber
//

import SwiftUI
import GRPCCore

struct ContentView: View {
    @State private var showCamera = false
    @State private var capturedImage: UIImage?
    @State private var descriptionText: String = ""
    @State private var followupQuestion: String = ""
    @State private var followupAnswer: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    
    // Use the shared gRPC client
    private let grpcClient = GrpcSceneDescriberClient.shared
    
    var body: some View {
        ZStack {
            NavigationView {
                VStack(spacing: 16) {
                    // Preview area
                    if let image = capturedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                            )
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6]))
                            .frame(height: 200)
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.viewfinder")
                                        .font(.system(size: 40))
                                        .foregroundColor(.secondary)
                                    Text("No photo yet")
                                        .foregroundColor(.secondary)
                                        .font(.subheadline)
                                }
                            )
                    }
                    
                    // Camera button
                    Button {
                        showCamera = true
                        descriptionText = ""
                        errorMessage = nil
                    } label: {
                        Label("Take Photo", systemImage: "camera")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .sheet(isPresented: $showCamera) {
                        CameraView { image in
                            capturedImage = image
                        }
                    }
                    
                    // Describe button (calls gRPC)
                    Button {
                        Task {
                            await describeCurrentScene()
                        }
                    } label: {
                        Label(
                            isLoading ? "Analyzing…" : "Describe Scene",
                            systemImage: isLoading ? "hourglass" : "text.bubble"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(capturedImage == nil || isLoading)
                    
                    if capturedImage != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Ask a question about this scene")
                                .font(.headline)
                            
                            TextField("e.g. What is the person doing?", text: $followupQuestion)
                                .textFieldStyle(.roundedBorder)
                            
                            Button {
                                Task { await askAboutCurrentScene() }
                            } label: {
                                Label(
                                    isLoading ? "Asking…" : "Ask About Scene",
                                    systemImage: "questionmark.circle"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .disabled(
                                capturedImage == nil ||
                                followupQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                                isLoading
                            )
                        }
                    }
                    // Error message
                    if let error = errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.footnote)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // Description output
                    if !descriptionText.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                            ScrollView {
                                Text(descriptionText)
                                    .font(.body)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(8)
                            }
                            .frame(height: 220)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(.systemGray6))
                            )
                        }
                    }
                    
                    Spacer()
                }
                .padding()
                .navigationTitle("Scene Describer")
            }
            
            // Full-screen overlay during gRPC call
            if isLoading {
                ProcessingOverlayView(image: capturedImage)
            }
        }
        .animation(.easeInOut, value: isLoading)
    }
    
    // MARK: - gRPC call
    
    @MainActor
    private func describeCurrentScene() async {
        guard let image = capturedImage else {
            errorMessage = "No image to describe."
            return
        }
        
        isLoading = true
        errorMessage = nil
        descriptionText = ""
        
        do {
            let description = try await grpcClient.describeScene(image: image)
            descriptionText = description
            print("✅ Describe current screen reply:", description)
        } catch {
            errorMessage = "Failed to get description: \(error.localizedDescription)"
        }
        
        isLoading = false
    }

    @MainActor
    private func askAboutCurrentScene() async {
        guard let image = capturedImage else {
            errorMessage = "No image to ask about."
            print("⚠️ No capturedImage when AskAboutScene pressed")
            return
        }

        let question = followupQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else {
            errorMessage = "Please type a question first."
            print("⚠️ Empty question for AskAboutScene")
           return
        }

        isLoading = true
        errorMessage = nil
        followupAnswer = ""
        print("▶️ Calling gRPC AskAboutScene with question: \(question)")

        do {
            let answer = try await grpcClient.askAboutScene(image: image, question: question)
            //followupAnswer = answer
            descriptionText = answer 
            print("✅ AskAboutScene reply:", answer)
        } catch {
            if let rpcError = error as? RPCError {
                print("❌ AskAboutScene RPCError")
                print("   code: \(rpcError.code)")
                print("   message: \(rpcError.message)")
            } else {
                print("❌ AskAboutScene non-gRPC error:", error)
            }
            errorMessage = "Failed to get answer: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
