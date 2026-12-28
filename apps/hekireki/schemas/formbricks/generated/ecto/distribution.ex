defmodule Formbricks.Distribution do
  @moduledoc """
  One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.

  Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
  and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
  link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
  change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
  survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
  `@@unique` has no `where`).

  @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
  @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
  @property slug - the pretty URL, unique instance-wide
  @property config - type-specific settings
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          type: atom(),
          status: atom(),
          is_survey_link: boolean(),
          survey_id: String.t(),
          access: atom(),
          pin: String.t() | nil,
          is_verify_email_enabled: boolean(),
          recaptcha: map() | list() | String.t() | number() | boolean() | nil,
          metadata: map() | list() | String.t() | number() | boolean(),
          slug: String.t() | nil,
          config: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workspace: Formbricks.Workspace.t() | nil,
          responses: [Formbricks.Response.t()],
          displays: [Formbricks.Display.t()],
          invites: [Formbricks.SurveyInvite.t()]
        }

  schema "Distribution" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:type, Ecto.Enum, values: [:link, :qr_code, :social_post, :website_embed, :email_embed])
    field(:status, Ecto.Enum, values: [:draft, :active, :paused, :archived], default: :draft)
    field(:is_survey_link, :boolean, default: false, source: :isSurveyLink)
    field(:survey_id, :string, source: :surveyId)
    field(:access, Ecto.Enum, values: [:anyone, :invite_only], default: :anyone)
    field(:pin, :string)
    field(:is_verify_email_enabled, :boolean, default: false, source: :isVerifyEmailEnabled)
    # [SurveyRecaptcha]
    field(:recaptcha, Formbricks.PrismaJson, default: %{"enabled" => false, "threshold" => 0.1})
    # [SurveyLinkMetadata]
    field(:metadata, Formbricks.PrismaJson, default: %{})
    field(:slug, :string)
    field(:config, Formbricks.PrismaJson, default: %{})
    field(:workspace_id, :string, source: :workspaceId)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    has_many(:responses, Formbricks.Response, foreign_key: :distribution_id, references: :id)
    has_many(:displays, Formbricks.Display, foreign_key: :distribution_id, references: :id)
    has_many(:invites, Formbricks.SurveyInvite, foreign_key: :distribution_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end