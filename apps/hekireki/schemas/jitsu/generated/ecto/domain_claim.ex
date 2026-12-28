defmodule Jitsu.DomainClaim do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Jitsu.PrismaDateTime, autogenerate: {Jitsu.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          workspace_id: String.t(),
          domain: String.t(),
          status: String.t(),
          verified_at: DateTime.t() | nil,
          verified_via: String.t() | nil,
          verified_value: String.t() | nil,
          last_checked_at: DateTime.t() | nil,
          last_error: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "DomainClaim" do
    field(:id, :string, primary_key: true)
    field(:workspace_id, :string, source: :workspaceId)
    field(:domain, :string)
    field(:status, :string, default: "pending")
    field(:verified_at, Jitsu.PrismaDateTime, source: :verifiedAt)
    field(:verified_via, :string, source: :verifiedVia)
    field(:verified_value, :string, source: :verifiedValue)
    field(:last_checked_at, Jitsu.PrismaDateTime, source: :lastCheckedAt)
    field(:last_error, :string, source: :lastError)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end