import Config

# Configure OpenAI API key
# You can set this via environment variable:
# export OPENAI_API_KEY="your-api-key-here"
config :openai,
  api_key: System.get_env("OPENAI_API_KEY"),
  organization_key: System.get_env("OPENAI_ORGANIZATION_KEY")

# Configure OpenTelemetry
# Get Arize credentials from environment:
# export ARIZE_SPACE_ID="your-space-id"
# export ARIZE_API_KEY="your-arize-api-key"
config :opentelemetry,
  resource: [
    {"service.name", "elixir-openai-demo"},
    {"service.version", "0.1.0"},
    {"model_id", System.get_env("MODEL_ID", "elixir-openai-project")},
    {"model_version", System.get_env("MODEL_VERSION", "v1")}
  ]

config :opentelemetry_exporter,
  otlp_protocol: :grpc,
  otlp_endpoint: System.get_env("OTLP_ENDPOINT", "https://otlp.arize.com/v1"),
  otlp_headers: [
    {"space_id", System.get_env("ARIZE_SPACE_ID") || ""},
    {"api_key", System.get_env("ARIZE_API_KEY") || ""}
  ]

# Import environment specific config
import_config "#{config_env()}.exs"

