defmodule Formbricks.MemberAttributeKey do
  @moduledoc """
  A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
  define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
  values for a key. The built-in Email attribute is never stored: it is read from the login email.

  @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
  @property label - The name shown as a column and field label
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          key: String.t(),
          label: String.t(),
          description: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          values: [Formbricks.MemberAttributeValue.t()],
          invite_values: [Formbricks.InviteAttributeValue.t()],
          dashboard_viewer_access: [Formbricks.FeedbackDirectoryViewerCondition.t()]
        }

  schema "MemberAttributeKey" do
    field(:id, :string, primary_key: true)
    field(:key, :string)
    field(:label, :string)
    field(:description, :string)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_many(:values, Formbricks.MemberAttributeValue, foreign_key: :attribute_key_id, references: :id)
    has_many(:invite_values, Formbricks.InviteAttributeValue, foreign_key: :attribute_key_id, references: :id)
    has_many(:dashboard_viewer_access, Formbricks.FeedbackDirectoryViewerCondition, foreign_key: :attribute_key_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end