defmodule Formbricks.Creative do
  @moduledoc """
  A feedback button, a banner or a Pop-up. Opens at most one Destination: a survey (`surveyId`), a link
  (`linkUrl`) or, for a feedback button or a banner, a Pop-up (`popupId`), never more than one.

  @property type - Fixed at creation.
  @property content - Per-type JSON (`FeedbackButtonContent` / `BannerContent` / `PopupContent` in the v3 spec), texts keyed by locale code.
  @property styling - Per-type JSON (`FeedbackButtonStyling` / `BannerStyling` / `PopupStyling` in the v3 spec). A Pop-up's kit is `brandKitId`, not part of the JSON.
  @property survey - The Destination survey, in the same workspace by construction of the composite key. For a Pop-up: the survey its Survey item holds, or the one its Button opens.
  @property brandKit - The brand kit a Pop-up wears (ADR 0109); `null` for the other types.
  @property popup - The Pop-up a feedback button or a banner opens, in the same workspace by construction of the composite key.
  @property delaySeconds - A Pop-up's delay before it shows; `null` or 0 is none. Pop-ups only.
  @property showConditions - Show when (`ZShowConditions`, shared with surveys); null always shows.
  @property autoSelectLanguage - The browser's language picks the texts' language when the site sets none; null (never chosen, as on Survey) is off.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          type: atom(),
          status: atom(),
          published_at: DateTime.t() | nil,
          archived_at: DateTime.t() | nil,
          content: map() | list() | String.t() | number() | boolean(),
          styling: map() | list() | String.t() | number() | boolean(),
          survey_id: String.t() | nil,
          link_url: String.t() | nil,
          popup_id: String.t() | nil,
          delay_seconds: integer() | nil,
          show_on: atom(),
          show_conditions: map() | list() | String.t() | number() | boolean() | nil,
          display_percentage: float() | nil,
          start_at: DateTime.t() | nil,
          end_at: DateTime.t() | nil,
          auto_select_language: boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workspace: Formbricks.Workspace.t() | nil,
          creator: Formbricks.User.t() | nil,
          brand_kit: Formbricks.BrandKit.t() | nil,
          triggers: [Formbricks.CreativeTrigger.t()],
          languages: [Formbricks.CreativeLanguage.t()],
          daily_stats: [Formbricks.CreativeDailyStat.t()],
          daily_page_stats: [Formbricks.CreativeDailyPageStat.t()]
        }

  schema "Creative" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:type, Ecto.Enum, values: [:feedbackButton, :banner, :popup])
    field(:status, Ecto.Enum, values: [:draft, :inProgress, :paused, :completed], default: :draft)
    field(:published_at, Formbricks.PrismaDateTime, source: :publishedAt)
    field(:archived_at, Formbricks.PrismaDateTime, source: :archivedAt)
    field(:content, Formbricks.PrismaJson)
    field(:styling, Formbricks.PrismaJson)
    field(:survey_id, :string, source: :surveyId)
    field(:link_url, :string, source: :linkUrl)
    field(:popup_id, :string, source: :popupId)
    field(:delay_seconds, :integer, source: :delaySeconds)
    field(:show_on, Ecto.Enum, values: [:pageView, :action, :creative], default: :pageView, source: :showOn)
    field(:show_conditions, Formbricks.PrismaJson, source: :showConditions)
    field(:display_percentage, :float, source: :displayPercentage)
    field(:start_at, Formbricks.PrismaDateTime, source: :startAt)
    field(:end_at, Formbricks.PrismaDateTime, source: :endAt)
    field(:auto_select_language, :boolean, source: :autoSelectLanguage)
    field(:workspace_id, :string, source: :workspaceId)
    field(:created_by, :string, source: :createdBy)
    field(:brand_kit_id, :string, source: :brandKitId)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    belongs_to(:creator, Formbricks.User, foreign_key: :created_by, define_field: false, type: :string)
    belongs_to(:brand_kit, Formbricks.BrandKit, foreign_key: :brand_kit_id, define_field: false, type: :string)
    has_many(:triggers, Formbricks.CreativeTrigger, foreign_key: :creative_id, references: :id)
    has_many(:languages, Formbricks.CreativeLanguage, foreign_key: :creative_id, references: :id)
    has_many(:daily_stats, Formbricks.CreativeDailyStat, foreign_key: :creative_id, references: :id)
    has_many(:daily_page_stats, Formbricks.CreativeDailyPageStat, foreign_key: :creative_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end