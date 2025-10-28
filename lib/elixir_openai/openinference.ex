defmodule ElixirOpenai.OpenInference do
  @moduledoc """
  OpenInference semantic conventions for LLM tracing.
  
  This module provides constants and helpers for instrumenting LLM calls
  according to the OpenInference specification.
  https://github.com/Arize-ai/openinference
  """

  # OpenInference Span Attributes
  @openinference_span_kind "openinference.span.kind"
  
  # Span Kinds
  @span_kind_llm "LLM"
  @span_kind_chain "CHAIN"
  @span_kind_agent "AGENT"
  @span_kind_tool "TOOL"
  @span_kind_retriever "RETRIEVER"
  @span_kind_embedding "EMBEDDING"
  
  # LLM Attributes
  @llm_model_name "llm.model_name"
  @llm_provider "llm.provider"
  @llm_input_messages "llm.input_messages"
  @llm_output_messages "llm.output_messages"
  @llm_invocation_parameters "llm.invocation_parameters"
  @llm_token_count_prompt "llm.token_count.prompt"
  @llm_token_count_completion "llm.token_count.completion"
  @llm_token_count_total "llm.token_count.total"
  
  # Input/Output
  @input_value "input.value"
  @input_mime_type "input.mime_type"
  @output_value "output.value"
  @output_mime_type "output.mime_type"
  
  # Session and User
  @session_id "session.id"
  @user_id "user.id"
  @metadata "metadata"

  def span_kind_llm, do: {@openinference_span_kind, @span_kind_llm}
  def span_kind_chain, do: {@openinference_span_kind, @span_kind_chain}
  def span_kind_agent, do: {@openinference_span_kind, @span_kind_agent}
  def span_kind_tool, do: {@openinference_span_kind, @span_kind_tool}
  def span_kind_retriever, do: {@openinference_span_kind, @span_kind_retriever}
  def span_kind_embedding, do: {@openinference_span_kind, @span_kind_embedding}

  def llm_model_name(model), do: {@llm_model_name, model}
  def llm_provider(provider), do: {@llm_provider, provider}
  def llm_input_messages(messages), do: {@llm_input_messages, Jason.encode!(messages)}
  def llm_output_messages(messages), do: {@llm_output_messages, Jason.encode!(messages)}
  def llm_invocation_parameters(params), do: {@llm_invocation_parameters, Jason.encode!(params)}
  def llm_token_count_prompt(count), do: {@llm_token_count_prompt, count}
  def llm_token_count_completion(count), do: {@llm_token_count_completion, count}
  def llm_token_count_total(count), do: {@llm_token_count_total, count}

  def input_value(value), do: {@input_value, value}
  def input_mime_type(mime), do: {@input_mime_type, mime}
  def output_value(value), do: {@output_value, value}
  def output_mime_type(mime), do: {@output_mime_type, mime}

  def session_id(id), do: {@session_id, id}
  def user_id(id), do: {@user_id, id}
  def metadata(meta), do: {@metadata, Jason.encode!(meta)}

  @doc """
  Create attributes map for an LLM span.
  """
  def llm_attributes(opts \\ []) do
    model = Keyword.get(opts, :model, "unknown")
    provider = Keyword.get(opts, :provider, "openai")
    messages = Keyword.get(opts, :messages, [])
    invocation_params = Keyword.get(opts, :invocation_parameters, %{})
    project_name = System.get_env("MODEL_ID", "elixir-openai-project")

    Map.new([
      span_kind_llm(),
      llm_model_name(model),
      llm_provider(provider),
      llm_input_messages(messages),
      llm_invocation_parameters(invocation_params),
      {"arize.project.name", project_name}
    ])
  end

  @doc """
  Add output attributes to an existing span.
  """
  def add_llm_output(span, response) do
    require OpenTelemetry.Span
    
    # Extract response content
    output_message = case response do
      %{choices: [%{"message" => message} | _]} -> [message]
      _ -> []
    end

    # Extract token counts
    usage = Map.get(response, :usage, %{})
    prompt_tokens = Map.get(usage, "prompt_tokens", 0)
    completion_tokens = Map.get(usage, "completion_tokens", 0)
    total_tokens = Map.get(usage, "total_tokens", 0)

    # Set attributes
    OpenTelemetry.Span.set_attributes(span, Map.new([
      llm_output_messages(output_message),
      llm_token_count_prompt(prompt_tokens),
      llm_token_count_completion(completion_tokens),
      llm_token_count_total(total_tokens)
    ]))
  end
end

