defmodule ElixirOpenai.Application do
  @moduledoc false
  use Application
  require Logger

  @impl true
  def start(_type, _args) do
    # Initialize OpenTelemetry
    :opentelemetry.set_default_tracer({:otel_tracer_default, :elixir_openai})
    
    # Print Arize configuration status
    print_arize_config()
    
    children = []
    opts = [strategy: :one_for_one, name: ElixirOpenai.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp print_arize_config do
    space_id = get_env_or_nil("ARIZE_SPACE_ID")
    api_key = get_env_or_nil("ARIZE_API_KEY")
    endpoint = System.get_env("OTLP_ENDPOINT", "https://otlp.arize.com/v1")

    IO.puts("\n" <> String.duplicate("=", 70))
    IO.puts("🔧 OpenTelemetry & Arize Configuration")
    IO.puts(String.duplicate("=", 70))

    case {space_id, api_key} do
      {nil, nil} ->
        IO.puts("⚠️  Arize: DISABLED (no credentials set)")
        IO.puts("   Traces will NOT be sent to Arize")
        IO.puts("   To enable, set: ARIZE_SPACE_ID and ARIZE_API_KEY")
        IO.puts("   Run: source setup_arize.sh")

      {nil, _} ->
        IO.puts("❌ Arize: ERROR - ARIZE_SPACE_ID not set")
        IO.puts("   Set with: export ARIZE_SPACE_ID=\"your-space-id\"")

      {_, nil} ->
        IO.puts("❌ Arize: ERROR - ARIZE_API_KEY not set")
        IO.puts("   Set with: export ARIZE_API_KEY=\"your-api-key\"")

      {sid, key} ->
        IO.puts("✅ Arize: ENABLED")
        IO.puts("   Space ID: #{sid}")
        IO.puts("   API Key:  #{mask_key(key)}")
        IO.puts("   Endpoint: #{endpoint}")
        IO.puts("   Project:  #{System.get_env("MODEL_ID", "elixir-openai-project")}")
        IO.puts("")
        IO.puts("   📊 Traces will be sent to https://app.arize.com/")
    end

    IO.puts(String.duplicate("=", 70) <> "\n")
  end

  # Get env var, treating empty strings as nil
  defp get_env_or_nil(key) do
    case System.get_env(key) do
      nil -> nil
      "" -> nil
      value -> value
    end
  end

  defp mask_key(key) when is_binary(key) do
    len = String.length(key)
    if len > 8 do
      first = String.slice(key, 0, 4)
      last = String.slice(key, -4, 4)
      "#{first}***#{last}"
    else
      "***#{String.slice(key, -4, 4)}"
    end
  end
  defp mask_key(_), do: "(not set)"
end

