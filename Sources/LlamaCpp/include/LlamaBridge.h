#ifndef LlamaBridge_h
#define LlamaBridge_h

#include <stddef.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef void* LlamaContextPtr;

// Initialize llama.cpp backend
void llama_bridge_init(void);

// Create a new llama context from a model file
LlamaContextPtr llama_bridge_create_context(const char* model_path, int n_ctx, int n_threads);

// Free the llama context
void llama_bridge_free_context(LlamaContextPtr ctx);

// Generate text completion
// Returns the generated text (caller must free the returned string)
char* llama_bridge_completion(
    LlamaContextPtr ctx,
    const char* prompt,
    int max_tokens,
    float temperature,
    float top_p,
    int top_k
);

// Get model name/description
char* llama_bridge_get_model_name(LlamaContextPtr ctx);

// Check if context is valid
bool llama_bridge_is_valid(LlamaContextPtr ctx);

// Free a string returned by the bridge
void llama_bridge_free_string(char* str);

#ifdef __cplusplus
}
#endif

#endif /* LlamaBridge_h */
