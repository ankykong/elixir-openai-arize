# Arize OpenTelemetry Setup Guide 🔍

This guide explains how to set up OpenTelemetry tracing with Arize for your Elixir OpenAI application.

## What is Arize?

Arize is an observability platform for AI/ML applications that helps you:
- Monitor LLM calls in production
- Track token usage and costs
- Analyze response quality
- Debug errors and latency issues
- Understand user interactions

## What is OpenInference?

OpenInference is a specification for LLM observability that standardizes how traces are captured. It defines semantic conventions for:
- LLM spans (model calls)
- Input/output messages
- Token counts
- Model parameters
- Session and user tracking

## Quick Setup

### 1. Get Arize Credentials

1. Sign up for a free Arize account: https://app.arize.com/auth/sign-up
2. Create a space or use your default space
3. Go to **Space Settings** (gear icon in the left sidebar)
4. Copy your **Space ID** and **API Key**

### 2. Set Environment Variables

#### Option A: Use the setup script (recommended)

```bash
source setup_arize.sh
```

The script will prompt you for your credentials and set them up.

#### Option B: Manual setup

```bash
export ARIZE_SPACE_ID="your-space-id-here"
export ARIZE_API_KEY="your-api-key-here"
```

To make these permanent, add them to your shell profile:

```bash
echo 'export ARIZE_SPACE_ID="your-space-id"' >> ~/.zshrc
echo 'export ARIZE_API_KEY="your-api-key"' >> ~/.zshrc
source ~/.zshrc
```

### 3. Run Your Application

```bash
# Make sure you also have your OpenAI key set
export OPENAI_API_KEY="your-openai-key"

# Start the application
iex -S mix
```

### 4. Make Some Calls

```elixir
# Simple call
{:ok, response} = ElixirOpenai.chat("What is Elixir?")

# With session tracking
{:ok, response} = ElixirOpenai.chat(
  "What is Elixir?",
  session_id: "session-123",
  user_id: "user-alice"
)
```

### 5. View in Arize

1. Go to https://app.arize.com/
2. Select your space
3. You should see a new project: "elixir-openai-project"
4. Click to view traces, spans, and analytics

## How It Works

### Architecture

```
Your Elixir App
    ↓
OpenTelemetry SDK (captures traces)
    ↓
OTLP Exporter (grpc)
    ↓
https://otlp.arize.com/v1
    ↓
Arize Platform
```

### What Gets Traced

Every OpenAI API call automatically creates a span with:

#### LLM Span Attributes (OpenInference)
- `openinference.span.kind` = "LLM"
- `llm.model_name` - e.g., "gpt-3.5-turbo"
- `llm.provider` - "openai"
- `llm.input_messages` - JSON array of input messages
- `llm.output_messages` - JSON array of output messages
- `llm.invocation_parameters` - temperature, max_tokens, etc.
- `llm.token_count.prompt` - Number of input tokens
- `llm.token_count.completion` - Number of output tokens
- `llm.token_count.total` - Total tokens used

#### Optional Attributes
- `session.id` - Group related calls
- `user.id` - Track individual users
- `input.value` - The user's prompt
- `output.value` - The model's response

### Code Example with Full Tracking

```elixir
# Start a conversation session
session_id = "conv-" <> :crypto.strong_rand_bytes(8) |> Base.encode16()

# First message
{:ok, r1} = ElixirOpenai.chat(
  "What is Elixir?",
  session_id: session_id,
  user_id: "alice",
  model: "gpt-4"
)

# Follow-up in same session
{:ok, r2} = ElixirOpenai.chat(
  "What are its main features?",
  session_id: session_id,
  user_id: "alice",
  model: "gpt-4"
)

# Different user, different session
{:ok, r3} = ElixirOpenai.chat(
  "Tell me about Phoenix framework",
  session_id: "conv-other",
  user_id: "bob",
  model: "gpt-3.5-turbo"
)
```

In Arize, you'll be able to:
- Filter by user_id to see all of Alice's or Bob's conversations
- Filter by session_id to see a specific conversation thread
- Compare performance between gpt-4 and gpt-3.5-turbo
- Track token usage per user or per session

## Advanced Configuration

### Custom Endpoint

If using a different OTLP endpoint:

```bash
export OTLP_ENDPOINT="https://your-endpoint.com/v1"
```

### Custom Project Name

Edit `config/config.exs`:

```elixir
config :opentelemetry,
  resource: %{
    "model.id": "my-custom-project-name",
    "model.version": "v2"
  }
```

### Batching Configuration

OpenTelemetry batches spans for efficiency. To customize:

Edit `config/config.exs` and add:

```elixir
config :opentelemetry,
  processors: [
    otel_batch_processor: %{
      exporter: {:otel_exporter_otlp, []},
      scheduled_delay_ms: 5000,  # Batch every 5 seconds
      max_queue_size: 2048
    }
  ]
```

## Troubleshooting

### No traces appearing in Arize

1. **Check credentials**:
   ```bash
   echo $ARIZE_SPACE_ID
   echo $ARIZE_API_KEY
   ```
   
2. **Check endpoint**:
   ```bash
   curl -I https://otlp.arize.com/v1
   ```
   Should return HTTP/2 headers.

3. **Check OpenTelemetry logs**:
   ```elixir
   # In iex
   :logger.set_application_level(:opentelemetry, :debug)
   ```

4. **Verify span creation**:
   ```elixir
   # Make a call and check if span was created
   require OpenTelemetry.Tracer
   OpenTelemetry.Tracer.with_span "test_span" do
     ElixirOpenai.chat("test")
   end
   ```

### Rate limiting

Arize has generous rate limits, but if you're sending massive volumes:
- Increase batch delay (see Advanced Configuration)
- Use sampling (only trace a percentage of calls)

### Memory usage

If you're concerned about memory:
- Enable batch processing (default)
- Set max queue size limits
- Consider sampling for high-volume production

## OpenInference Resources

- **Specification**: https://github.com/Arize-ai/openinference
- **Python SDK**: https://github.com/Arize-ai/openinference/tree/main/python
- **Examples**: https://github.com/Arize-ai/openinference/tree/main/examples

## Arize Resources

- **Documentation**: https://docs.arize.com/
- **Quickstart**: https://docs.arize.com/arize/quickstart
- **Slack Community**: https://join.slack.com/t/arize-ai/shared_invite/

## OpenTelemetry Resources

- **Elixir SDK**: https://opentelemetry.io/docs/instrumentation/erlang/
- **Specification**: https://opentelemetry.io/docs/specs/otel/
- **Semantic Conventions**: https://opentelemetry.io/docs/specs/semconv/

## Support

If you have questions:
1. Check Arize docs: https://docs.arize.com/
2. Join Arize Slack: https://join.slack.com/t/arize-ai/
3. File an issue on GitHub

Happy tracing! 🚀

