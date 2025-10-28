import SwiftUI

struct ContentView: View {
    @StateObject private var llamaState = LlamaState()
    @State private var userMessage = ""
    @State private var showingModelPicker = false
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack {
                // Chat messages
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(llamaState.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            if isLoading {
                                HStack {
                                    ProgressView()
                                        .padding(.horizontal)
                                    Text("Generating response...")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                    }
                    .onChange(of: llamaState.messages.count) { _ in
                        if let lastMessage = llamaState.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()

                // Input area
                HStack {
                    TextField("Type your message...", text: $userMessage, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...5)
                        .disabled(!llamaState.isModelLoaded)

                    Button(action: sendMessage) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                            .foregroundColor(llamaState.isModelLoaded && !userMessage.isEmpty ? .blue : .gray)
                    }
                    .disabled(!llamaState.isModelLoaded || userMessage.isEmpty || isLoading)
                }
                .padding()
            }
            .navigationTitle(llamaState.modelName ?? "Geist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingModelPicker = true }) {
                        Image(systemName: "doc.text")
                    }
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    if llamaState.isModelLoaded {
                        Button("Clear") {
                            llamaState.clearMessages()
                        }
                    }
                }
            }
            .sheet(isPresented: $showingModelPicker) {
                ModelPickerView(llamaState: llamaState)
            }
        }
    }

    private func sendMessage() {
        guard !userMessage.isEmpty else { return }

        let message = userMessage
        userMessage = ""
        isLoading = true

        Task {
            await llamaState.sendMessage(message)
            isLoading = false
        }
    }
}

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
            }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .padding(12)
                    .background(message.isUser ? Color.blue : Color(.systemGray5))
                    .foregroundColor(message.isUser ? .white : .primary)
                    .cornerRadius(16)

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            if !message.isUser {
                Spacer()
            }
        }
    }
}

struct ModelPickerView: View {
    @ObservedObject var llamaState: LlamaState
    @Environment(\.dismiss) var dismiss
    @State private var showingFilePicker = false

    var body: some View {
        NavigationView {
            VStack {
                if llamaState.isModelLoaded {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)

                        Text("Model Loaded")
                            .font(.headline)

                        if let modelName = llamaState.modelName {
                            Text(modelName)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Button("Load Different Model") {
                            showingFilePicker = true
                        }
                        .buttonStyle(.bordered)
                        .padding(.top)
                    }
                    .padding()
                } else {
                    VStack(spacing: 24) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)

                        Text("Load a Model")
                            .font(.headline)

                        Text("Select a GGUF model file to get started")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Button("Choose Model File") {
                            showingFilePicker = true
                        }
                        .buttonStyle(.borderedProminent)

                        Divider()
                            .padding(.vertical)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Instructions:")
                                .font(.headline)

                            Text("1. Download a GGUF model file")
                            Text("2. Transfer it to your iPhone using Files app or iTunes")
                            Text("3. Select it using the button above")
                            Text("4. Start chatting!")
                        }
                        .font(.callout)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                    .padding()
                }
            }
            .navigationTitle("Model Selection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.data],
                allowsMultipleSelection: false
            ) { result in
                handleModelSelection(result)
            }
        }
    }

    private func handleModelSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            Task {
                await llamaState.loadModel(from: url)
            }

        case .failure(let error):
            print("Error selecting model: \(error)")
        }
    }
}

struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp: Date
}

#Preview {
    ContentView()
}
