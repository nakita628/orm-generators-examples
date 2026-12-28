defmodule LangWatch.ClickHouseServerMove do
  @moduledoc """
  An organization's move between ClickHouse servers, owned by process-stores: one row per
  organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
  Spec: specs/private-dataplane/clickhouse-live-switch.feature.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          organization_id: String.t(),
          label: String.t(),
          number: integer(),
          phase: String.t(),
          held_since: DateTime.t() | nil,
          held_until: DateTime.t() | nil,
          write_database: String.t() | nil,
          write_role: String.t() | nil,
          return_role: String.t() | nil,
          direction: String.t() | nil,
          note: String.t() | nil,
          copied_since: DateTime.t() | nil,
          updated_at: DateTime.t(),
          inserted_at: DateTime.t()
        }

  schema "ClickHouseServerMove" do
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    # The label of the staged route the organization moves to or back from.
    field(:label, :string)
    # Grows with every change, so a process reports exactly the state it follows.
    field(:number, :integer)
    # open | held
    field(:phase, :string)
    # When the hold began, and when any reader opens it again unless its driver renews it.
    field(:held_since, LangWatch.PrismaDateTime, source: :heldSince)
    field(:held_until, LangWatch.PrismaDateTime, source: :heldUntil)
    # The database of aliases its writes go through; null while no move is prepared.
    field(:write_database, :string, source: :writeDatabase)
    # On a managed server, which has no alias tables: the role its writes name instead.
    field(:write_role, :string, source: :writeRole)
    # The role its writes name once a hold ran out, while the user's default role is closed.
    field(:return_role, :string, source: :returnRole)
    # out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched.
    field(:direction, :string)
    # Why the state last changed, for the operator who reads it.
    field(:note, :string)
    # Every row written before this is on the other server; null until a full copy ended.
    field(:copied_since, LangWatch.PrismaDateTime, source: :copiedSince)
    field(:updated_at, LangWatch.PrismaDateTime, autogenerate: true, source: :updatedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end