import Foundation
import LlamaCpp

class LlamaState: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isModelLoaded = false
    @Published var modelName: String?

    private var context: OpaquePointer?
    private let queue = DispatchQueue(label: "com.geist.llama", qos: .userInitiated)

    // Model parameters
    private let contextSize = 2048
    private let maxTokens = 512
    private let temperature: Float = 0.7
    private let topP: Float = 0.9
    private let topK: Int32 = 40

    init() {
        llama_bridge_init()
    }

    deinit {
        if let ctx = context {
            llama_bridge_free_context(ctx)
        }
    }

    func loadModel(from url: URL) async {
        await MainActor.run {
            isModelLoaded = false
            modelName = nil
        }

        // Start accessing security-scoped resource
        guard url.startAccessingSecurityScopedResource() else {
            print("Failed to access security-scoped resource")
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }

        // Get the file path
        let path = url.path

        await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self = self else { return }

            // Free existing context
            if let oldContext = self.context {
                llama_bridge_free_context(oldContext)
                self.context = nil
            }

            // Create new context
            let newContext = llama_bridge_create_context(
                path,
                Int32(self.contextSize),
                Int32(ProcessInfo.processInfo.activeProcessorCount)
            )

            guard llama_bridge_is_valid(newContext) else {
                print("Failed to create llama context")
                return
            }

            self.context = newContext

            // Get model name
            if let modelNamePtr = llama_bridge_get_model_name(newContext) {
                let name = String(cString: modelNamePtr)
                llama_bridge_free_string(modelNamePtr)

                await MainActor.run {
                    self.modelName = name
                    self.isModelLoaded = true
                    self.addSystemMessage("Model loaded successfully. You can start chatting!")
                }
            }
        }.value
    }

    func sendMessage(_ text: String) async {
        guard let ctx = context else {
            await MainActor.run {
                addSystemMessage("Error: No model loaded")
            }
            return
        }

        // Add user message
        await MainActor.run {
            messages.append(Message(
                text: text,
                isUser: true,
                timestamp: Date()
            ))
        }

        // Build prompt with chat history
        let prompt = buildPrompt(userMessage: text)

        // Generate response
        await Task.detached(priority: .userInitiated) { [weak self] in
            guard let self = self else { return }

            let responsePtr = llama_bridge_completion(
                ctx,
                prompt,
                Int32(self.maxTokens),
                self.temperature,
                self.topP,
                Int32(self.topK)
            )

            if let responsePtr = responsePtr {
                let response = String(cString: responsePtr)
                llama_bridge_free_string(responsePtr)

                await MainActor.run {
                    self.messages.append(Message(
                        text: response.trimmingCharacters(in: .whitespacesAndNewlines),
                        isUser: false,
                        timestamp: Date()
                    ))
                }
            } else {
                await MainActor.run {
                    self.addSystemMessage("Error generating response")
                }
            }
        }.value
    }

    func clearMessages() {
        messages.removeAll()
    }

    private func buildPrompt(userMessage: String) -> String {
        var prompt = ""

        // Add system prompt
        prompt += "You are a helpful AI assistant running on an iPhone.\n\n"

        // Add recent chat history (last 5 exchanges to keep context manageable)
        let recentMessages = messages.suffix(10)
        for message in recentMessages {
            if message.isUser {
                prompt += "User: \(message.text)\n"
            } else {
                prompt += "Assistant: \(message.text)\n"
            }
        }

        // Add current user message
        prompt += "User: \(userMessage)\n"
        prompt += "Assistant:"

        return prompt
    }

    private func addSystemMessage(_ text: String) {
        messages.append(Message(
            text: text,
            isUser: false,
            timestamp: Date()
        ))
    }
}
