defmodule Formbricks.Segment do
  @moduledoc """
  Defines a segment of contacts based on attributes.
  Used for targeting surveys to specific user groups.

  @property id - Unique identifier for the segment
  @property title - Display name of the segment
  @property filters - Rules defining the segment
  @property isPrivate - Whether the segment is private
  @property directory - The contact directory this segment belongs to
  @property workspace - The workspace the segment was created in; never used for lookup or access
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          title: String.t(),
          description: String.t() | nil,
          is_private: boolean(),
          filters: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workspace: Formbricks.Workspace.t() | nil,
          directory: Formbricks.ContactDirectory.t() | nil,
          surveys: [Formbricks.Survey.t()]
        }

  schema "Segment" do
    field(:id, :string, primary_key: true)
    field(:title, :string)
    field(:description, :string)
    field(:is_private, :boolean, default: true, source: :isPrivate)
    # [SegmentFilter]
    field(:filters, Formbricks.PrismaJson, default: [])
    field(:workspace_id, :string, source: :workspaceId)
    field(:directory_id, :string, source: :directoryId)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    belongs_to(:directory, Formbricks.ContactDirectory, foreign_key: :directory_id, define_field: false, type: :string)
    has_many(:surveys, Formbricks.Survey, foreign_key: :segment_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end