defmodule OpenPanel.ProfileDeletion do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: OpenPanel.PrismaDateTime, autogenerate: {OpenPanel.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: Ecto.UUID.t(),
          profile_id: String.t() | nil,
          status: atom(),
          requested_at: DateTime.t(),
          session_ids: [String.t()],
          attempts: integer(),
          next_attempt_at: DateTime.t() | nil,
          hidden_at: DateTime.t() | nil,
          completed_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: OpenPanel.Project.t() | nil
        }

  schema "profile_deletions" do
    field(:id, Ecto.UUID, primary_key: true, read_after_writes: true)
    field(:profile_id, :string, source: :profileId)
    field(:status, Ecto.Enum, values: [:pending, :hidden, :done], default: :pending)
    field(:requested_at, OpenPanel.PrismaDateTime, autogenerate: true, source: :requestedAt)
    field(:session_ids, {:array, :string}, source: :sessionIds)
    field(:attempts, :integer, default: 0)
    field(:next_attempt_at, OpenPanel.PrismaDateTime, source: :nextAttemptAt)
    field(:hidden_at, OpenPanel.PrismaDateTime, source: :hiddenAt)
    field(:completed_at, OpenPanel.PrismaDateTime, source: :completedAt)
    field(:project_id, :string, source: :projectId)
    belongs_to(:project, OpenPanel.Project, foreign_key: :project_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end