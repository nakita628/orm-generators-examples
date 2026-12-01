defmodule LangWatch.TracePlanLimitRefusal do
  @moduledoc """
  Ingestion batches refused for the plan limit, one row per project and UTC day, owned by trace.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          project_id: String.t(),
          day: Date.t(),
          refusals: integer(),
          updated_at: DateTime.t()
        }

  schema "TracePlanLimitRefusal" do
    field(:project_id, :string, primary_key: true, source: :projectId)
    field(:day, LangWatch.PrismaDate, primary_key: true)
    field(:refusals, :integer, default: 0)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end