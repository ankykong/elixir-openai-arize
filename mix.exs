defmodule ElixirOpenai.MixProject do
  use Mix.Project

  def project do
    [
      app: :elixir_openai,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :opentelemetry, :opentelemetry_exporter],
      mod: {ElixirOpenai.Application, []}
    ]
  end

  defp deps do
    [
      {:openai, "~> 0.6.1"},
      {:jason, "~> 1.4"},
      {:opentelemetry, "~> 1.5"},
      {:opentelemetry_api, "~> 1.4"},
      {:opentelemetry_exporter, "~> 1.8"}
    ]
  end
end

