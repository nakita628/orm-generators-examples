defmodule Langfuse.HaloAutomation do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          instruction: String.t(),
          schedule_cursor: DateTime.t(),
          paused_at: DateTime.t() | nil,
          deleted_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: Langfuse.Project.t() | nil,
          creator: Langfuse.User.t() | nil,
          triggers: [Langfuse.HaloAutomationTrigger.t()],
          runs: [Langfuse.HaloAutomationRun.t()]
        }

  schema "halo_automations" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:instruction, :string)
    field(:schedule_cursor, Langfuse.PrismaDateTime)
    field(:paused_at, Langfuse.PrismaDateTime)
    field(:deleted_at, Langfuse.PrismaDateTime)
    belongs_to(:project, Langfuse.Project, foreign_key: :project_id, type: :string)
    belongs_to(:creator, Langfuse.User, foreign_key: :created_by_user_id, type: :string)
    has_many(:triggers, Langfuse.HaloAutomationTrigger, foreign_key: :automation_id, references: :id)
    has_many(:runs, Langfuse.HaloAutomationRun, foreign_key: :automation_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end