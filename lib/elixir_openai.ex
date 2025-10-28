defmodule ElixirOpenai do
  @moduledoc """
  A simple Elixir application to demonstrate OpenAI API integration with OpenTelemetry tracing.
  """

  require OpenTelemetry.Tracer
  require OpenTelemetry.Span
  alias ElixirOpenai.OpenInference

  @doc """
  Sends a chat completion request to OpenAI.

  ## Examples

      iex> ElixirOpenai.chat("What is Elixir?")
      {:ok, "Elixir is a functional, concurrent programming language..."}

      iex> ElixirOpenai.chat("Tell me a joke")
      {:ok, "Why did the developer go broke? Because they used up all their cache!"}

  """
  def chat(prompt, opts \\ []) do
    model = Keyword.get(opts, :model, "gpt-3.5-turbo")
    temperature = Keyword.get(opts, :temperature, 0.7)
    max_tokens = Keyword.get(opts, :max_tokens, 500)
    session_id = Keyword.get(opts, :session_id)
    user_id = Keyword.get(opts, :user_id)

    messages = [
      %{role: "system", content: "You are a helpful assistant."},
      %{role: "user", content: prompt}
    ]

    invocation_params = %{
      temperature: temperature,
      max_tokens: max_tokens
    }

    # Create span attributes with OpenInference conventions
    base_attributes = OpenInference.llm_attributes(
      model: model,
      provider: "openai",
      messages: messages,
      invocation_parameters: invocation_params
    )

    # Add session and user IDs if provided
    attributes = base_attributes
      |> maybe_add_session_id(session_id)
      |> maybe_add_user_id(user_id)
      |> Map.put_new(elem(OpenInference.input_value(prompt), 0), elem(OpenInference.input_value(prompt), 1))

    # Start a traced span
    OpenTelemetry.Tracer.with_span "chat_completion", %{attributes: attributes} do
      result = OpenAI.chat_completion(
        model: model,
        messages: messages,
        temperature: temperature,
        max_tokens: max_tokens
      )

      case result do
        {:ok, response = %{choices: [%{"message" => %{"content" => content}} | _]}} ->
          # Add output attributes to the span
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenInference.add_llm_output(ctx, response)
          OpenTelemetry.Span.set_attribute(ctx, elem(OpenInference.output_value(content), 0), elem(OpenInference.output_value(content), 1))
          
          {:ok, content}

        {:error, reason} ->
          # Record the error
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenTelemetry.Span.set_status(ctx, OpenTelemetry.status(:error, inspect(reason)))
          {:error, reason}
      end
    end
  end

  defp maybe_add_session_id(attrs, nil), do: attrs
  defp maybe_add_session_id(attrs, session_id) do
    {key, value} = OpenInference.session_id(session_id)
    Map.put(attrs, key, value)
  end

  defp maybe_add_user_id(attrs, nil), do: attrs
  defp maybe_add_user_id(attrs, user_id) do
    {key, value} = OpenInference.user_id(user_id)
    Map.put(attrs, key, value)
  end

  @doc """
  Sends a streaming chat completion request to OpenAI.

  ## Examples

      ElixirOpenai.chat_stream("Tell me a story", fn chunk ->
        IO.write(chunk)
      end)

  """
  def chat_stream(prompt, callback_fn, opts \\ []) do
    model = Keyword.get(opts, :model, "gpt-3.5-turbo")
    temperature = Keyword.get(opts, :temperature, 0.7)
    session_id = Keyword.get(opts, :session_id)
    user_id = Keyword.get(opts, :user_id)

    messages = [
      %{role: "system", content: "You are a helpful assistant."},
      %{role: "user", content: prompt}
    ]

    invocation_params = %{
      temperature: temperature,
      stream: true
    }

    # Create span attributes with OpenInference conventions
    base_attributes = OpenInference.llm_attributes(
      model: model,
      provider: "openai",
      messages: messages,
      invocation_parameters: invocation_params
    )

    attributes = base_attributes
      |> maybe_add_session_id(session_id)
      |> maybe_add_user_id(user_id)
      |> Map.put_new(elem(OpenInference.input_value(prompt), 0), elem(OpenInference.input_value(prompt), 1))

    # Start a traced span
    OpenTelemetry.Tracer.with_span "chat_completion_stream", %{attributes: attributes} do
      result = OpenAI.chat_completion(
        model: model,
        messages: messages,
        temperature: temperature,
        stream: true
      )

      accumulated_content = case result do
        {:ok, stream} ->
          # Stream is returned in an ok tuple
          process_stream(stream, callback_fn)

        stream when is_struct(stream, Stream) ->
          # Stream is returned directly
          process_stream(stream, callback_fn)

        {:error, reason} ->
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenTelemetry.Span.set_status(ctx, OpenTelemetry.status(:error, inspect(reason)))
          {:error, reason}
      end

      case accumulated_content do
        {:error, _} = err -> err
        content when is_binary(content) ->
          # Add output to span
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenTelemetry.Span.set_attribute(ctx, elem(OpenInference.output_value(content), 0), elem(OpenInference.output_value(content), 1))
          {:ok, :completed}
      end
    end
  end

  defp process_stream(stream, callback_fn) do
    stream
    |> Enum.reduce("", fn
      %{"choices" => [%{"delta" => %{"content" => content}} | _]}, acc when is_binary(content) ->
        callback_fn.(content)
        acc <> content

      _, acc ->
        acc
    end)
  end

  @doc """
  Generates an image using DALL-E.

  ## Examples

      iex> ElixirOpenai.generate_image("A sunset over mountains")
      {:ok, "https://..."}

  """
  def generate_image(prompt, opts \\ []) do
    size = Keyword.get(opts, :size, "1024x1024")
    n = Keyword.get(opts, :n, 1)
    session_id = Keyword.get(opts, :session_id)
    user_id = Keyword.get(opts, :user_id)
    project_name = System.get_env("MODEL_ID", "elixir-openai-project")

    attributes = %{
      elem(OpenInference.input_value(prompt), 0) => elem(OpenInference.input_value(prompt), 1),
      "image.size" => size,
      "image.count" => n,
      "llm.provider" => "openai",
      "llm.model_name" => "dall-e",
      "arize.project.name" => project_name
    }
    |> maybe_add_session_id(session_id)
    |> maybe_add_user_id(user_id)

    OpenTelemetry.Tracer.with_span "image_generation", %{attributes: attributes} do
      result = OpenAI.images_generations(
        prompt: prompt,
        size: size,
        n: n
      )

      case result do
        {:ok, %{data: [%{"url" => url} | _]}} ->
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenTelemetry.Span.set_attribute(ctx, elem(OpenInference.output_value(url), 0), elem(OpenInference.output_value(url), 1))
          {:ok, url}

        {:error, reason} ->
          ctx = OpenTelemetry.Tracer.current_span_ctx()
          OpenTelemetry.Span.set_status(ctx, OpenTelemetry.status(:error, inspect(reason)))
          {:error, reason}
      end
    end
  end

  @doc """
  Lists available OpenAI models.
  """
  def list_models do
    case OpenAI.models() do
      {:ok, %{data: models}} ->
        {:ok, Enum.map(models, & &1["id"])}

      {:error, reason} ->
        {:error, reason}
    end
  end
end

