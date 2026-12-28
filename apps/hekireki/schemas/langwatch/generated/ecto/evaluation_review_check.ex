defmodule LangWatch.EvaluationReviewCheck do
  @moduledoc """
  What one daily check of an online evaluation counted (ADR-283): never a trace id or text.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          kind: String.t(),
          day: String.t(),
          evaluator_version: integer() | nil,
          compared: integer(),
          agreed: integer(),
          note: String.t() | nil,
          created_at: DateTime.t()
        }

  schema "EvaluationReviewCheck" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    # thumbs | rejudge
    field(:kind, :string)
    # The UTC day it ran, YYYY-MM-DD
    field(:day, :string)
    # The evaluator version it checked; null when the evaluation has none
    field(:evaluator_version, :integer, source: :evaluatorVersion)
    field(:compared, :integer)
    field(:agreed, :integer)
    # Why judging again ended early: budget | errors | no_model | no_results
    field(:note, :string)
    field(:created_at, LangWatch.PrismaDateTime, source: :createdAt)
  end
end