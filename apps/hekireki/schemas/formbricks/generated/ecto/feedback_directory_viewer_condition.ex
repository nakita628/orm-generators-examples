defmodule Formbricks.FeedbackDirectoryViewerCondition do
  @moduledoc """
  One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
  the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
  Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).

  @property field - A Feedback Record string field id, or `ed:<key>` for an embedded-data key
  @property attributeKey - The Member attribute matched against; null means the built-in Email
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          field: String.t(),
          order: integer(),
          inserted_at: DateTime.t(),
          feedback_directory: Formbricks.FeedbackDirectory.t() | nil,
          attribute_key: Formbricks.MemberAttributeKey.t() | nil
        }

  schema "FeedbackDirectoryViewerCondition" do
    field(:id, :string, primary_key: true)
    field(:field, :string)
    field(:order, :integer, default: 0)
    field(:feedback_directory_id, :string, source: :feedbackDirectoryId)
    field(:attribute_key_id, :string, source: :attributeKeyId)
    belongs_to(:feedback_directory, Formbricks.FeedbackDirectory, foreign_key: :feedback_directory_id, define_field: false, type: :string)
    belongs_to(:attribute_key, Formbricks.MemberAttributeKey, foreign_key: :attribute_key_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end