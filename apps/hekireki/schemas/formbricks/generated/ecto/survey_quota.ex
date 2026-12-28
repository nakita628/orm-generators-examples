defmodule Formbricks.SurveyQuota do
  @moduledoc """
  Represents a quota configuration for a survey.
  Defines response limits and conditions for quota management.

  @property id - Unique identifier for the quota
  @property survey - The survey this quota belongs to
  @property name - Display name for the quota
  @property limit - Maximum number of responses allowed
  @property conditions - JSON object containing quota conditions
  @property action - Action to take when quota is reached
  @property endingCardId - Optional ending card to show when quota is reached
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          limit: integer(),
          logic: map() | list() | String.t() | number() | boolean(),
          action: atom(),
          ending_card_id: String.t() | nil,
          count_partial_submissions: boolean(),
          screened_in_count: integer(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          survey: Formbricks.Survey.t() | nil,
          quota_links: [Formbricks.ResponseQuotaLink.t()]
        }

  schema "SurveyQuota" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:limit, :integer)
    # [SurveyQuotaLogic]
    field(:logic, Formbricks.PrismaJson, default: %{})
    field(:action, Ecto.Enum, values: [:endSurvey, :continueSurvey])
    field(:ending_card_id, :string, source: :endingCardId)
    field(:count_partial_submissions, :boolean, default: false, source: :countPartialSubmissions)
    # The quota's screened-in links whose response counts (`countPartialSubmissions`, or a finished response),
    # maintained on screening and setting changes. Enforcement still counts live links (ENG-3784).
    field(:screened_in_count, :integer, default: 0, source: :screenedInCount)
    field(:survey_id, :string, source: :surveyId)
    belongs_to(:survey, Formbricks.Survey, foreign_key: :survey_id, define_field: false, type: :string)
    has_many(:quota_links, Formbricks.ResponseQuotaLink, foreign_key: :quota_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end