defmodule LangWatch.EvaluationAuditSwitch do
  @moduledoc """
  The online evaluations a member lets a stronger model judge again; no row means off (ADR-283).
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          monitor_id: String.t(),
          project_id: String.t(),
          enabled_by_id: String.t(),
          enabled_at: DateTime.t()
        }

  schema "EvaluationAuditSwitch" do
    field(:monitor_id, :string, primary_key: true, source: :monitorId)
    field(:project_id, :string, source: :projectId)
    field(:enabled_by_id, :string, source: :enabledById)
    field(:enabled_at, LangWatch.PrismaDateTime, source: :enabledAt)
  end
end