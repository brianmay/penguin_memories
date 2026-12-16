defmodule PenguinMemories.MixProject do
  use Mix.Project

  def project do
    [
      app: :penguin_memories,
      version: "0.1.0",
      elixir: "~> 1.7",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      elixirc_options: [warnings_as_errors: true],
      dialyzer: dialyzer(),
      compilers: [:phoenix_live_view, :yecc, :leex] ++ Mix.compilers(),
      licenses: ["AGPL-3.0"],
      links: %{"GitHub" => "https://github.com/brianmay/penguin_memories"},
      listeners: [Phoenix.CodeReloader]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {PenguinMemories.Application, []},
      extra_applications: [:logger, :runtime_tools, :os_mon, :md]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.8.0"},
      {:phoenix_html, "~> 4.4.0"},
      {:phoenix_html_helpers, "~> 1.0"},
      {:phoenix_live_view, "~> 1.2.0"},
      {:phoenix_live_dashboard, "~> 0.9.0"},
      {:phoenix_view, "~> 2.0"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.3.0"},
      {:phoenix_ecto, "~> 4.1"},
      {:decimal, "~> 3.1", override: true},
      {:ecto_sql, "~> 3.4"},
      {:plug_crypto, "~> 2.2", override: true},
      {:ecto_psql_extras, "~> 0.2"},
      {:postgrex, ">= 0.0.0"},
      {:geo_postgis, "~> 3.7"},
      {:geocalc, "~> 0.8"},
      {:floki, ">= 0.0.0"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:phoenix_live_reload, "~> 1.7.0", only: :dev},
      {:gettext, "~> 1.0"},
      {:jason, "~> 1.0"},
      {:plug_cowboy, "~> 2.0"},
      {:mox, "~> 1.3.0", only: :test},
      {:paginator, "~> 1.2.0"},
      {:csv, "~> 3.2"},
      {:md, "~> 0.15.0"},
      {:mogrify, "~> 0.10.0"},
      {:thumbnex, "~> 0.6.0"},
      {:temp, "~> 0.4"},
      {:libcluster, "~> 3.3"},
      {:dialyxir, "~> 1.4.0", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.4", only: [:dev, :test], runtime: false},
      {:assertions, "~> 0.10", only: [:dev, :test], runtime: false},
      {:oidcc, "~> 3.7"},
      {:oidcc_plug, "~> 0.5"},
      {:tz, "~> 0.28.1"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup", "cmd npm install --prefix assets"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]
    ]
  end

  defp dialyzer do
    [
      ignore_warnings: "dialyzer.ignore-warnings.exs",
      plt_core_path: "priv/plts",
      plt_file: {:no_warn, "priv/plts/dialyzer.plt"},
      plt_add_apps: [:ex_unit]
    ]
  end
end
