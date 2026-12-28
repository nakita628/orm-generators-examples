defmodule Formbricks.SurveyUserCollaborator do
  @moduledoc """
  A member collaborating on a survey by name, capped by their own workspace access (ADR-0117).

  The `survey_collaborator_route_*` triggers remove the row when the member loses their last route to the
  workspace, and refuse one for a member without a route (ADR-0118).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          user_id: String.t(),
          survey_id: String.t(),
          workspace_id: String.t(),
          permission: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          user: Formbricks.User.t() | nil
        }

  schema "SurveyUserCollaborator" do
    field(:survey_id, :string, primary_key: true, source: :surveyId)
    field(:workspace_id, :string, source: :workspaceId)
    field(:permission, Ecto.Enum, values: [:read, :write], default: :read)
    field(:user_id, :string, primary_key: true, source: :userId)
    belongs_to(:user, Formbricks.User, foreign_key: :user_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end