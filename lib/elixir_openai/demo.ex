defmodule ElixirOpenai.Demo do
  @moduledoc """
  Demo module with example functions to quickly test OpenAI integration with tracing.
  """

  def run do
    IO.puts("\n🚀 ElixirOpenai Demo with OpenTelemetry Tracing\n")
    IO.puts("=" <> String.duplicate("=", 50))
    
    # Check if Arize is configured
    arize_configured? = System.get_env("ARIZE_SPACE_ID") && System.get_env("ARIZE_API_KEY")
    
    if arize_configured? do
      IO.puts("\n✅ Arize observability: ENABLED")
      IO.puts("   Traces will be sent to https://app.arize.com/")
    else
      IO.puts("\n⚠️  Arize observability: DISABLED")
      IO.puts("   Set ARIZE_SPACE_ID and ARIZE_API_KEY to enable")
      IO.puts("   Run: source setup_arize.sh")
    end

    # Demo 1: Simple chat with tracking
    IO.puts("\n📝 Demo 1: Chat with Session/User Tracking")
    IO.puts("-" <> String.duplicate("-", 50))

    session_id = "demo-session-" <> generate_id()
    
    case ElixirOpenai.chat(
      "What is Elixir in one sentence?",
      session_id: session_id,
      user_id: "demo-user"
    ) do
      {:ok, response} ->
        IO.puts("Response: #{response}")
        if arize_configured? do
          IO.puts("\n📊 Trace info:")
          IO.puts("   Session ID: #{session_id}")
          IO.puts("   User ID: demo-user")
          IO.puts("   Check Arize dashboard for full trace details")
        end

      {:error, reason} ->
        IO.puts("Error: #{inspect(reason)}")
    end

    # Demo 2: Streaming chat with tracking
    IO.puts("\n\n📝 Demo 2: Streaming Chat with Tracking")
    IO.puts("-" <> String.duplicate("-", 50))
    IO.puts("Response: ")

    case ElixirOpenai.chat_stream(
      "Tell me a short joke about programming",
      fn chunk -> IO.write(chunk) end,
      session_id: session_id,
      user_id: "demo-user"
    ) do
      {:ok, :completed} ->
        IO.puts("\n✓ Streaming completed")
        if arize_configured? do
          IO.puts("   (Same session as Demo 1 - see conversation flow in Arize)")
        end

      {:error, reason} ->
        IO.puts("\nError: #{inspect(reason)}")
    end

    # Demo 3: List models
    IO.puts("\n\n📋 Demo 3: Available Models (first 5)")
    IO.puts("-" <> String.duplicate("-", 50))

    case ElixirOpenai.list_models() do
      {:ok, models} ->
        models
        |> Enum.take(5)
        |> Enum.each(fn model -> IO.puts("  • #{model}") end)

      {:error, reason} ->
        IO.puts("Error: #{inspect(reason)}")
    end

    IO.puts("\n" <> String.duplicate("=", 52))
    IO.puts("✓ Demo completed!\n")
    
    if arize_configured? do
      IO.puts("\n📊 Next Steps:")
      IO.puts("   1. Visit https://app.arize.com/")
      IO.puts("   2. Select your space")
      IO.puts("   3. Look for project: 'elixir-openai-project'")
      IO.puts("   4. View traces, token usage, and latency metrics")
      IO.puts("   5. Filter by session_id: #{session_id}")
    end
    
    IO.puts("")
  end

  def quick_chat(prompt, opts \\ []) do
    IO.puts("\n💬 Asking: #{prompt}")
    IO.puts("-" <> String.duplicate("-", 50))

    # Generate session/user if not provided
    opts = opts
      |> Keyword.put_new(:session_id, "quick-" <> generate_id())
      |> Keyword.put_new(:user_id, "quick-user")

    case ElixirOpenai.chat(prompt, opts) do
      {:ok, response} ->
        IO.puts("Response: #{response}")
        IO.puts("\n📊 Session: #{opts[:session_id]}, User: #{opts[:user_id]}\n")

      {:error, reason} ->
        IO.puts("Error: #{inspect(reason)}\n")
    end
  end

  defp generate_id do
    :crypto.strong_rand_bytes(4) |> Base.encode16(case: :lower)
  end
end

