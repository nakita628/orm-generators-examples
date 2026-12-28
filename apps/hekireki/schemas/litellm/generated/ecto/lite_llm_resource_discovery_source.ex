defmodule LiteLLM.LiteLLMResourceDiscoverySource do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          source_id: Ecto.UUID.t(),
          name: String.t(),
          credential_name: String.t(),
          scope: String.t(),
          provider: String.t(),
          resource_type: String.t(),
          account: String.t() | nil,
          project: String.t() | nil,
          region: String.t() | nil,
          project_number: String.t() | nil,
          revision: integer(),
          inventory_revision: integer(),
          interval_seconds: integer(),
          crashes: integer(),
          failures: integer(),
          state: String.t(),
          due: DateTime.t(),
          retry_after: DateTime.t() | nil,
          scan_id: Ecto.UUID.t() | nil,
          expires: DateTime.t() | nil,
          attempted: DateTime.t() | nil,
          successful_finish: DateTime.t() | nil,
          result: String.t() | nil,
          error: String.t() | nil,
          inventory: [LiteLLM.LiteLLMResourceDiscoveryInventory.t()]
        }

  schema "LiteLLM_ResourceDiscoverySource" do
    field(:source_id, Ecto.UUID, primary_key: true)
    field(:name, :string)
    field(:credential_name, :string)
    field(:scope, :string)
    field(:provider, :string)
    field(:resource_type, :string)
    field(:account, :string)
    field(:project, :string)
    field(:region, :string)
    field(:project_number, :string)
    field(:revision, :integer, default: 1)
    field(:inventory_revision, :integer, default: 0)
    field(:interval_seconds, :integer)
    field(:crashes, :integer, default: 0)
    field(:failures, :integer, default: 0)
    field(:state, :string, default: "active")
    field(:due, LiteLLM.PrismaDateTime)
    field(:retry_after, LiteLLM.PrismaDateTime)
    field(:scan_id, Ecto.UUID)
    field(:expires, LiteLLM.PrismaDateTime)
    field(:attempted, LiteLLM.PrismaDateTime)
    field(:successful_finish, LiteLLM.PrismaDateTime)
    field(:result, :string)
    field(:error, :string)
    has_many(:inventory, LiteLLM.LiteLLMResourceDiscoveryInventory, foreign_key: :source_id, references: :source_id)
  end
end