defmodule Trigger.McpOrganizationPolicy do
  @moduledoc """
  Per-organization switches for remote MCP access. No row means everything is allowed.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          allow_mcp: boolean(),
          allow_connections: boolean(),
          allow_personal_tokens: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Trigger.Organization.t() | nil,
          updated_by: Trigger.User.t() | nil
        }

  schema "McpOrganizationPolicy" do
    field(:id, :string, primary_key: true)
    field(:allow_mcp, :boolean, default: true, source: :allowMcp)
    field(:allow_connections, :boolean, default: true, source: :allowConnections)
    field(:allow_personal_tokens, :boolean, default: true, source: :allowPersonalTokens)
    field(:organization_id, :string, source: :organizationId)
    field(:updated_by_id, :string, source: :updatedById)
    belongs_to(:organization, Trigger.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    belongs_to(:updated_by, Trigger.User, foreign_key: :updated_by_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end