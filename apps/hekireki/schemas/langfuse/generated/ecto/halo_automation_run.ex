defmodule Langfuse.HaloAutomationRun do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          occurrence_key: String.t() | nil,
          scheduled_at: DateTime.t() | nil,
          instruction: String.t(),
          status: String.t(),
          reason: String.t() | nil,
          agent_run_id: String.t() | nil,
          agent_run_project_id: String.t() | nil,
          inserted_at: DateTime.t(),
          automation: Langfuse.HaloAutomation.t() | nil,
          manually_triggered_by_user: Langfuse.User.t() | nil
        }

  schema "halo_automation_runs" do
    field(:id, :string, primary_key: true)
    field(:occurrence_key, :string)
    field(:scheduled_at, Langfuse.PrismaDateTime)
    field(:instruction, :string)
    field(:status, :string)
    field(:reason, :string)
    field(:agent_run_id, :string)
    field(:agent_run_project_id, :string)
    belongs_to(:automation, Langfuse.HaloAutomation, foreign_key: :automation_id, type: :string)
    belongs_to(:manually_triggered_by_user, Langfuse.User, foreign_key: :manually_triggered_by_user_id, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end