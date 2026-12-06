defmodule Langfuse.GatewayAiConnection do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          provider: atom(),
          encrypted_credential: String.t(),
          display_secret: String.t(),
          created_by_id: String.t() | nil,
          status: atom(),
          allowed_models: map() | list() | String.t() | number() | boolean() | nil,
          custom_models: map() | list() | String.t() | number() | boolean(),
          config: map() | list() | String.t() | number() | boolean() | nil,
          base_url: String.t() | nil,
          extra_headers: String.t() | nil,
          extra_header_keys: [String.t()],
          external_id: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil
        }

  schema "gateway_ai_connections" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:provider, Ecto.Enum, values: [OPENAI: "openai", ANTHROPIC: "anthropic", BEDROCK: "bedrock", OPENROUTER: "openrouter", XAI: "xai", VERCEL: "vercel", AZURE: "azure", GOOGLE_AI_STUDIO: "google_ai_studio", VERTEX: "vertex", ALIBABA_CLOUD: "alibaba_cloud"])
    field(:encrypted_credential, :string, source: :encrypted_credentials)
    field(:display_secret, :string, source: :display_secret_key)
    field(:created_by_id, :string)
    field(:status, Ecto.Enum, values: [ENABLED: "enabled", DISABLED: "disabled", ERROR: "error"], default: :ENABLED)
    field(:allowed_models, Langfuse.PrismaJson)
    field(:custom_models, Langfuse.PrismaJson, default: [])
    field(:config, Langfuse.PrismaJson)
    field(:base_url, :string)
    field(:extra_headers, :string)
    field(:extra_header_keys, {:array, :string})
    field(:external_id, :string)
    belongs_to(:organization, Langfuse.Organization, foreign_key: :organization_id, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end