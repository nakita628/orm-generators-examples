defmodule Formbricks.FeedbackSourceSurveyScope do
  @moduledoc """
  Question selection for one survey, retained when it has no eligible elements.
  Reconciliation reads this scope. FeedbackSource.elementScope is a summary for legacy readers.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          workspace_id: String.t(),
          feedback_source_id: String.t(),
          survey_id: String.t(),
          element_scope: atom()
        }

  schema "FeedbackSourceSurveyScope" do
    field(:workspace_id, :string, primary_key: true, source: :workspaceId)
    field(:feedback_source_id, :string, primary_key: true)
    field(:survey_id, :string, primary_key: true, source: :surveyId)
    field(:element_scope, Ecto.Enum, values: [:all, :specific], default: :specific, source: :elementScope)
  end
end