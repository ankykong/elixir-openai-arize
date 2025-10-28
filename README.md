# ElixirOpenai

A simple Elixir application demonstrating OpenAI API integration with OpenTelemetry tracing and Arize observability.

## Features

- 💬 Chat completions with GPT models
- 🌊 Streaming chat responses
- 🎨 Image generation with DALL-E
- 📋 List available models
- 🚀 Easy-to-use demo functions
- 📊 **OpenTelemetry tracing with OpenInference semantic conventions**
- 🔍 **Arize observability integration**

## Prerequisites

- Elixir 1.14 or later
- An OpenAI API key ([Get one here](https://platform.openai.com/api-keys))
- **[Optional]** An Arize account for observability ([Sign up for free](https://app.arize.com/auth/sign-up))

## Setup

1. **Install dependencies:**
   ```bash
   mix deps.get
   ```

2. **Set your API credentials:**

   **⭐ Recommended: Use .env file (persistent)**
   ```bash
   # Create .env from template
   cp env.template .env
   
   # Edit with your credentials
   nano .env
   
   # Load environment
   source load_env.sh
   ```
   
   See **[ENV_SETUP.md](ENV_SETUP.md)** for complete instructions.
   
   **Alternative: Manual export (temporary)**
   ```bash
   # Required
   export OPENAI_API_KEY="your-api-key-here"
   
   # Optional (for Arize)
   export ARIZE_SPACE_ID="your-space-id"
   export ARIZE_API_KEY="your-arize-api-key"
   ```

3. **Get your credentials:**
   - OpenAI: https://platform.openai.com/api-keys
   - Arize: https://app.arize.com/ (Space Settings, optional for observability)

4. **Compile the project:**
   ```bash
   mix compile
   ```

## Quick Demo

Run the built-in demo to see all features in action:

```bash
iex -S mix
```

Then in the IEx shell:

```elixir
# Run the full demo
ElixirOpenai.Demo.run()

# Or ask a quick question
ElixirOpenai.Demo.quick_chat("What is functional programming?")
```

## Usage Examples

### Basic Chat Completion

```elixir
# Simple chat
{:ok, response} = ElixirOpenai.chat("What is Elixir?")
IO.puts(response)

# With options
{:ok, response} = ElixirOpenai.chat(
  "Explain Phoenix framework", 
  model: "gpt-4",
  temperature: 0.5,
  max_tokens: 200
)
```

### Streaming Chat

```elixir
ElixirOpenai.chat_stream("Tell me a story", fn chunk ->
  IO.write(chunk)
end)
```

### Image Generation

```elixir
{:ok, image_url} = ElixirOpenai.generate_image(
  "A futuristic city at sunset",
  size: "1024x1024"
)
IO.puts("Image URL: #{image_url}")
```

### List Available Models

```elixir
{:ok, models} = ElixirOpenai.list_models()
IO.inspect(models, limit: :infinity)
```

## Running from Command Line

You can also run demos directly from the command line:

```bash
# Run the demo
mix run -e "ElixirOpenai.Demo.run()"

# Quick chat
mix run -e 'ElixirOpenai.Demo.quick_chat("Hello, OpenAI!")'
```

## Project Structure

```
elixir-openai/
├── lib/
│   ├── elixir_openai.ex           # Main API module
│   ├── elixir_openai/
│   │   ├── application.ex         # Application supervisor
│   │   └── demo.ex                # Demo functions
├── config/
│   ├── config.exs                 # Main config
│   ├── dev.exs                    # Development config
│   ├── prod.exs                   # Production config
│   └── test.exs                   # Test config
├── mix.exs                        # Project definition
└── README.md                      # This file
```

## API Functions

### `ElixirOpenai.chat/2`

Send a chat completion request to OpenAI.

**Parameters:**
- `prompt` (String) - The user's message
- `opts` (Keyword) - Options:
  - `:model` - Model to use (default: "gpt-3.5-turbo")
  - `:temperature` - Randomness (0-2, default: 0.7)
  - `:max_tokens` - Maximum response length (default: 500)

**Returns:**
- `{:ok, response}` on success
- `{:error, reason}` on failure

### `ElixirOpenai.chat_stream/3`

Send a streaming chat completion request.

**Parameters:**
- `prompt` (String) - The user's message
- `callback_fn` (Function) - Function to call with each chunk
- `opts` (Keyword) - Same as `chat/2`

### `ElixirOpenai.generate_image/2`

Generate an image using DALL-E.

**Parameters:**
- `prompt` (String) - Image description
- `opts` (Keyword) - Options:
  - `:size` - Image size (default: "1024x1024")
  - `:n` - Number of images (default: 1)

**Returns:**
- `{:ok, image_url}` on success
- `{:error, reason}` on failure

### `ElixirOpenai.list_models/0`

List all available OpenAI models.

**Returns:**
- `{:ok, models}` - List of model IDs
- `{:error, reason}` on failure

## OpenTelemetry & Arize Observability

This application includes built-in OpenTelemetry tracing with OpenInference semantic conventions, allowing you to observe and analyze your LLM calls in real-time.

### Features

- **Automatic tracing** - All OpenAI API calls are automatically traced
- **OpenInference conventions** - Follows standardized semantic conventions for LLM observability
- **Session & User tracking** - Track conversations by session and user
- **Token counting** - Monitor prompt and completion token usage
- **Error tracking** - Capture and analyze errors
- **Latency monitoring** - Track response times

### Captured Metrics

Each LLM call captures:
- Model name and provider
- Input/output messages
- Token counts (prompt, completion, total)
- Invocation parameters (temperature, max_tokens, etc.)
- Session and user IDs (if provided)
- Latency and timing information
- Error details (if any)

### Using Session and User IDs

Track conversations by providing session and user IDs:

```elixir
# Single chat with tracking
{:ok, response} = ElixirOpenai.chat(
  "What is Elixir?",
  session_id: "session-123",
  user_id: "user-456"
)

# Streaming with tracking
ElixirOpenai.chat_stream(
  "Tell me a story",
  fn chunk -> IO.write(chunk) end,
  session_id: "session-123",
  user_id: "user-456"
)
```

### Viewing Traces in Arize

1. Set up your Arize credentials (see Setup section)
2. Run your application
3. Visit your [Arize dashboard](https://app.arize.com/)
4. Navigate to your project to view traces

You'll see:
- Request/response traces
- Token usage analytics
- Latency distributions
- Error rates
- User and session analytics

### OpenInference Specification

This implementation follows the [OpenInference specification](https://github.com/Arize-ai/openinference) for LLM observability, ensuring compatibility with:
- Arize AI Platform
- Phoenix (open-source observability)
- Any OpenTelemetry-compatible backend

## Configuration

The application uses environment variables for configuration:

- `OPENAI_API_KEY` - Your OpenAI API key (required)
- `OPENAI_ORGANIZATION_KEY` - Your organization key (optional)
- `ARIZE_SPACE_ID` - Your Arize space ID (optional, for observability)
- `ARIZE_API_KEY` - Your Arize API key (optional, for observability)
- `OTLP_ENDPOINT` - OTLP endpoint (default: "https://otlp.arize.com/v1")

## Development

Format code:
```bash
mix format
```

Run tests:
```bash
mix test
```

Start IEx with the application:
```bash
iex -S mix
```

## Troubleshooting

### "API key not set" error

Make sure you've exported your OpenAI API key:
```bash
export OPENAI_API_KEY="your-key-here"
```

Verify it's set:
```bash
echo $OPENAI_API_KEY
```

### Dependencies won't install

Try clearing the build and deps directories:
```bash
rm -rf _build deps
mix deps.get
```

### Rate limit errors

If you're hitting rate limits, try:
- Using a lower temperature
- Reducing max_tokens
- Adding delays between requests
- Upgrading your OpenAI plan

## License

MIT

## Resources

- [OpenAI API Documentation](https://platform.openai.com/docs)
- [Elixir OpenAI Library](https://hexdocs.pm/openai/)
- [Elixir Lang](https://elixir-lang.org/)

