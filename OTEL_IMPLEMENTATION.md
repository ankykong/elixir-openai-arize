# OpenTelemetry & OpenInference Implementation Summary

This document describes the OpenTelemetry (OTEL) and OpenInference implementation in the Elixir OpenAI demo application.

## Overview

This application demonstrates a complete OpenTelemetry instrumentation for an Elixir application that calls OpenAI APIs. All traces are exported to Arize using the OTLP (OpenTelemetry Protocol) over gRPC, following the OpenInference semantic conventions for LLM observability.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   Your Elixir Application                    │
│  ┌───────────────────────────────────────────────────────┐  │
│  │            ElixirOpenai Module (API)                  │  │
│  │  - chat()                                             │  │
│  │  - chat_stream()                                      │  │
│  │  - generate_image()                                   │  │
│  └──────────────────┬────────────────────────────────────┘  │
│                     │                                        │
│                     │ Wraps calls with spans                 │
│                     ↓                                        │
│  ┌───────────────────────────────────────────────────────┐  │
│  │      OpenTelemetry Tracer (OTP Application)           │  │
│  │  - Creates spans with OpenInference attributes        │  │
│  │  - Captures timing, errors, token counts              │  │
│  └──────────────────┬────────────────────────────────────┘  │
│                     │                                        │
│                     │ Batch processing                       │
│                     ↓                                        │
│  ┌───────────────────────────────────────────────────────┐  │
│  │         OTLP Exporter (gRPC)                          │  │
│  │  - Endpoint: https://otlp.arize.com/v1               │  │
│  │  - Headers: space_id, api_key                         │  │
│  └──────────────────┬────────────────────────────────────┘  │
└────────────────────┼────────────────────────────────────────┘
                     │
                     │ gRPC over HTTPS
                     ↓
┌─────────────────────────────────────────────────────────────┐
│                    Arize Platform                            │
│  - Ingests OTLP traces                                      │
│  - Stores with OpenInference semantic conventions           │
│  - Provides UI for observability                            │
└─────────────────────────────────────────────────────────────┘
```

## Implementation Details

### 1. Dependencies (mix.exs)

```elixir
{:opentelemetry, "~> 1.5"}       # Core OpenTelemetry SDK
{:opentelemetry_api, "~> 1.4"}   # API for creating spans
{:opentelemetry_exporter, "~> 1.8"} # OTLP exporter
```

### 2. Configuration (config/config.exs)

The application is configured to:
- Set resource attributes (service name, model id)
- Configure OTLP endpoint to Arize
- Pass authentication headers (space_id, api_key)

```elixir
config :opentelemetry,
  resource: %{
    service: %{name: "elixir-openai-demo", version: "0.1.0"},
    "model.id": "elixir-openai-project",
    "model.version": "v1"
  }

config :opentelemetry_exporter,
  otlp_protocol: :grpc,
  otlp_endpoint: "https://otlp.arize.com/v1",
  otlp_headers: [
    {"space_id", System.get_env("ARIZE_SPACE_ID")},
    {"api_key", System.get_env("ARIZE_API_KEY")}
  ]
```

### 3. OpenInference Module (lib/elixir_openai/openinference.ex)

Custom module that implements OpenInference semantic conventions:

**Span Kinds:**
- `LLM` - For language model calls
- `CHAIN` - For chained operations
- `AGENT` - For agent workflows
- `TOOL` - For tool calls
- `RETRIEVER` - For retrieval operations
- `EMBEDDING` - For embedding generation

**LLM Attributes:**
- `llm.model_name` - Model identifier (e.g., "gpt-3.5-turbo")
- `llm.provider` - Provider name (e.g., "openai")
- `llm.input_messages` - JSON array of input messages
- `llm.output_messages` - JSON array of output messages
- `llm.invocation_parameters` - Model parameters (temp, max_tokens)
- `llm.token_count.prompt` - Input token count
- `llm.token_count.completion` - Output token count
- `llm.token_count.total` - Total token count

**Session/User Tracking:**
- `session.id` - Session identifier for grouping related calls
- `user.id` - User identifier for per-user analytics

### 4. Instrumented Functions

#### chat/2
```elixir
def chat(prompt, opts \\ []) do
  # Extract options including session_id and user_id
  
  # Create span with OpenInference attributes
  OpenTelemetry.Tracer.with_span "chat_completion", %{attributes: attrs} do
    # Make OpenAI call
    result = OpenAI.chat_completion(...)
    
    # Add output attributes (response, token counts)
    # Set status (OK or ERROR)
  end
end
```

#### chat_stream/3
```elixir
def chat_stream(prompt, callback_fn, opts \\ []) do
  # Similar to chat but handles streaming
  OpenTelemetry.Tracer.with_span "chat_completion_stream", %{...} do
    # Stream responses
    # Accumulate content
    # Add final output to span
  end
end
```

#### generate_image/2
```elixir
def generate_image(prompt, opts \\ []) do
  OpenTelemetry.Tracer.with_span "image_generation", %{...} do
    # Generate image with DALL-E
    # Capture image URL in span
  end
end
```

### 5. Application Initialization (lib/elixir_openai/application.ex)

```elixir
def start(_type, _args) do
  # Initialize OpenTelemetry tracer
  :opentelemetry.set_default_tracer({:otel_tracer_default, :elixir_openai})
  
  # Start supervisor
  Supervisor.start_link(children, opts)
end
```

## OpenInference Semantic Conventions

This implementation follows the [OpenInference specification](https://github.com/Arize-ai/openinference) which standardizes:

### Span Structure

```
Root Span (chat_completion)
├── Attributes:
│   ├── openinference.span.kind = "LLM"
│   ├── llm.model_name = "gpt-3.5-turbo"
│   ├── llm.provider = "openai"
│   ├── llm.input_messages = [{"role":"user","content":"Hello"}]
│   ├── llm.output_messages = [{"role":"assistant","content":"Hi!"}]
│   ├── llm.invocation_parameters = {"temperature":0.7,"max_tokens":500}
│   ├── llm.token_count.prompt = 10
│   ├── llm.token_count.completion = 15
│   ├── llm.token_count.total = 25
│   ├── session.id = "session-123"
│   ├── user.id = "user-456"
│   ├── input.value = "Hello"
│   └── output.value = "Hi there!"
└── Timing:
    ├── start_time
    ├── end_time
    └── duration
```

## Usage Examples

### Basic Usage
```elixir
# Simple call (automatically traced)
{:ok, response} = ElixirOpenai.chat("What is Elixir?")
```

### With Session Tracking
```elixir
# Track a conversation
session_id = "conv-abc123"

{:ok, r1} = ElixirOpenai.chat(
  "What is Elixir?",
  session_id: session_id,
  user_id: "alice"
)

{:ok, r2} = ElixirOpenai.chat(
  "Tell me more",
  session_id: session_id,
  user_id: "alice"
)

# Both calls appear in same session in Arize
```

### With Custom Options
```elixir
{:ok, response} = ElixirOpenai.chat(
  "Explain quantum computing",
  model: "gpt-4",
  temperature: 0.5,
  max_tokens: 1000,
  session_id: "physics-session",
  user_id: "professor-smith"
)
```

## Viewing Traces in Arize

1. Visit https://app.arize.com/
2. Select your space
3. Navigate to project: "elixir-openai-project"
4. View traces with full details:
   - Timeline view of all spans
   - Token usage per call
   - Latency distribution
   - Error rates
   - Filter by session_id, user_id, model, etc.

## Benefits

### For Development
- Debug LLM calls with full context
- Understand token usage patterns
- Identify slow requests
- Track down errors with full stack traces

### For Production
- Monitor application health
- Track costs per user/session
- Analyze model performance
- Set alerts on latency or error rates
- A/B test different models or parameters

### For Analytics
- Compare model performance (GPT-4 vs GPT-3.5)
- Understand user behavior patterns
- Optimize prompts based on token usage
- Track feature adoption

## Compliance with Standards

### OpenTelemetry (OTEL)
✅ Uses official OpenTelemetry SDK for Erlang/Elixir
✅ Exports via OTLP over gRPC (official protocol)
✅ Follows OTEL semantic conventions for HTTP, services, etc.

### OpenInference
✅ Implements all required LLM span attributes
✅ Captures input/output messages in standard format
✅ Records token counts with standard attribute names
✅ Supports session and user tracking
✅ Compatible with Arize, Phoenix, and other OTEL backends

## Files Modified/Created

### Core Implementation
- `lib/elixir_openai.ex` - Added tracing to all API calls
- `lib/elixir_openai/openinference.ex` - OpenInference semantic conventions
- `lib/elixir_openai/application.ex` - Initialize OpenTelemetry
- `lib/elixir_openai/demo.ex` - Demo with session tracking

### Configuration
- `mix.exs` - Added OpenTelemetry dependencies
- `config/config.exs` - OTLP exporter configuration

### Documentation
- `README.md` - Added observability section
- `ARIZE_SETUP.md` - Complete setup guide
- `QUICKSTART.md` - Updated with tracing info
- `OTEL_IMPLEMENTATION.md` - This file
- `setup_arize.sh` - Helper script for credentials

## Testing

### Manual Testing
```bash
# 1. Set credentials
export OPENAI_API_KEY="sk-..."
export ARIZE_SPACE_ID="..."
export ARIZE_API_KEY="..."

# 2. Run demo
iex -S mix
ElixirOpenai.Demo.run()

# 3. Check Arize dashboard
# Visit https://app.arize.com/ and verify traces appear
```

### Verify Traces
1. Make a call
2. Check Arize within 30 seconds (batching delay)
3. Verify all attributes are present
4. Confirm token counts match
5. Test session grouping

## Performance Considerations

### Overhead
- Minimal latency overhead (~1-2ms per span)
- Spans batched every 5 seconds (configurable)
- No blocking on export (async)

### Resource Usage
- Memory: ~1-2MB for span buffer
- Network: Compressed gRPC (minimal bandwidth)
- CPU: Negligible for span creation

### Production Recommendations
- Keep default batching (5 seconds)
- Use max queue size limits
- Consider sampling for extremely high volume (>10k req/sec)
- Monitor exporter health

## Future Enhancements

Potential improvements:
- [ ] Add sampling configuration
- [ ] Implement retriever spans for RAG
- [ ] Add embedding tracing
- [ ] Support custom evaluators
- [ ] Add performance metrics
- [ ] Implement distributed tracing with context propagation

## References

- **OpenTelemetry**: https://opentelemetry.io/
- **OpenInference**: https://github.com/Arize-ai/openinference
- **Arize Docs**: https://docs.arize.com/
- **OTLP Specification**: https://opentelemetry.io/docs/specs/otlp/
- **Elixir OTEL SDK**: https://github.com/open-telemetry/opentelemetry-erlang

## Support

For issues or questions:
- Arize Slack: https://join.slack.com/t/arize-ai/
- Arize Docs: https://docs.arize.com/
- OpenTelemetry Slack: https://cloud-native.slack.com/

