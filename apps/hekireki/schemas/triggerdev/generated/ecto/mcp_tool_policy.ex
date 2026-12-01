defmodule Trigger.McpToolPolicy do
  @moduledoc """
  Per-organization choice of whether a remote MCP write tool asks for confirmation. No row means ASK.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          tool_name: String.t(),
          mode: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Trigger.Organization.t() | nil,
          updated_by: Trigger.User.t() | nil
        }

  schema "McpToolPolicy" do
    field(:id, :string, primary_key: true)
    field(:tool_name, :string, source: :toolName)
    field(:mode, Ecto.Enum, values: [:ASK, :SKIP])
    field(:organization_id, :string, source: :organizationId)
    field(:updated_by_id, :string, source: :updatedById)
    belongs_to(:organization, Trigger.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    belongs_to(:updated_by, Trigger.User, foreign_key: :updated_by_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end