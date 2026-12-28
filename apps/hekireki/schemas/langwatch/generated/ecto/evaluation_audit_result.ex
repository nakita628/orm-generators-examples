defmodule LangWatch.EvaluationAuditResult do
  @moduledoc """
  One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
  of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          evaluation_id: String.t(),
          trace_id: String.t(),
          evaluator_version: integer() | nil,
          model: String.t(),
          day: String.t(),
          agreement: String.t(),
          passed: boolean() | nil,
          label: String.t() | nil,
          error: String.t() | nil,
          cost_usd: float() | nil,
          created_at: DateTime.t()
        }

  schema "EvaluationAuditResult" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    # The stored result that was judged again
    field(:evaluation_id, :string, source: :evaluationId)
    field(:trace_id, :string, source: :traceId)
    field(:evaluator_version, :integer, source: :evaluatorVersion)
    field(:model, :string)
    # The UTC day it was judged again, YYYY-MM-DD
    field(:day, :string)
    # agrees | differs | not_compared
    field(:agreement, :string)
    field(:passed, :boolean)
    field(:label, :string)
    field(:error, :string)
    field(:cost_usd, :float, source: :costUsd)
    field(:created_at, LangWatch.PrismaDateTime, source: :createdAt)
  end
end