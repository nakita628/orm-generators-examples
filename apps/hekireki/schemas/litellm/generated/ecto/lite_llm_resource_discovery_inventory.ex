defmodule LiteLLM.LiteLLMResourceDiscoveryInventory do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          source_id: Ecto.UUID.t(),
          resource_type: String.t(),
          external_id: String.t(),
          name: String.t(),
          version: String.t() | nil,
          first_seen: DateTime.t(),
          last_seen: DateTime.t(),
          missing_since: DateTime.t() | nil,
          source: LiteLLM.LiteLLMResourceDiscoverySource.t() | nil
        }

  schema "LiteLLM_ResourceDiscoveryInventory" do
    field(:resource_type, :string, primary_key: true)
    field(:external_id, :string, primary_key: true)
    field(:name, :string)
    field(:version, :string)
    field(:first_seen, LiteLLM.PrismaDateTime)
    field(:last_seen, LiteLLM.PrismaDateTime)
    field(:missing_since, LiteLLM.PrismaDateTime)
    field(:source_id, Ecto.UUID, primary_key: true)
    belongs_to(:source, LiteLLM.LiteLLMResourceDiscoverySource, foreign_key: :source_id, define_field: false, type: Ecto.UUID, references: :source_id)
  end
end