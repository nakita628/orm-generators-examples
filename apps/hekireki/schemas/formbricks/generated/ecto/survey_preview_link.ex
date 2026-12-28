defmodule Formbricks.SurveyPreviewLink do
  @moduledoc """
  A survey's one preview link (`GLOSSARY.md`, "Preview link"; ADR 0120). The row is made the first time the
  link is turned on; a survey without one has its link off. A table of its own, so no read, copy or export
  of a survey carries the token.

  @property enabled - Whether the link is on. Turning it off keeps the token for the next time
  @property tokenHash - SHA-256 of the token, what an open finds the survey by
  @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          survey_id: String.t(),
          enabled: boolean(),
          token_hash: String.t(),
          token_encrypted: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          survey: Formbricks.Survey.t() | nil
        }

  schema "SurveyPreviewLink" do
    field(:enabled, :boolean)
    field(:token_hash, :string, source: :tokenHash)
    field(:token_encrypted, :string, source: :tokenEncrypted)
    field(:survey_id, :string, primary_key: true, source: :surveyId)
    belongs_to(:survey, Formbricks.Survey, foreign_key: :survey_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end