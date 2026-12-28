defmodule Formbricks.SurveyTeamCollaborator do
  @moduledoc """
  A team collaborating on a survey (ADR-0117). The stored level is kept as chosen and capped by the team's
  own workspace access when it is checked, so a team whose access is lowered and raised again gets it back.

  The row references the team's access to the workspace, so losing that access removes it for good
  (ADR-0118).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          survey_id: String.t(),
          workspace_id: String.t(),
          team_id: String.t(),
          permission: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "SurveyTeamCollaborator" do
    field(:survey_id, :string, primary_key: true, source: :surveyId)
    field(:workspace_id, :string, source: :workspaceId)
    field(:team_id, :string, primary_key: true, source: :teamId)
    field(:permission, Ecto.Enum, values: [:read, :write], default: :read)
    timestamps(inserted_at_source: :created_at)
  end
end