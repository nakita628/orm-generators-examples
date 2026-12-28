defmodule LangWatch.ExperimentResultFeedback do
  @moduledoc """
  One person's verdict on one stored output of an experiment. Plain ids, no relations.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          experiment_id: String.t(),
          result_key: String.t(),
          run_id: String.t(),
          row_index: integer(),
          target_id: String.t(),
          trace_id: String.t() | nil,
          user_id: String.t() | nil,
          verdict: String.t(),
          comment: String.t() | nil,
          category: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "ExperimentResultFeedback" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:experiment_id, :string, source: :experimentId)
    # "v1:" + sha256 of the output judged; see experiment-result-feedback-key.rules.ts
    field(:result_key, :string, source: :resultKey)
    # The run it was last given in; information only, not part of the identity.
    field(:run_id, :string, source: :runId)
    # The run's row, not the board's.
    field(:row_index, :integer, source: :rowIndex)
    field(:target_id, :string, source: :targetId)
    field(:trace_id, :string, source: :traceId)
    # Null once the author is erased.
    field(:user_id, :string, source: :userId)
    # "up" or "down", checked by Zod at the boundary.
    field(:verdict, :string)
    field(:comment, :string)
    # A short free-text label the author put on the output; checked for length by Zod.
    field(:category, :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end