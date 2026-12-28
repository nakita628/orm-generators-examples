defmodule Formbricks.FeedbackDirectory do
  @moduledoc """
  Represents a feedback directory (Hub tenant) owned by an organization.
  Directories group feedback data and are assigned to workspaces for access control.

  @property id - Unique identifier for the directory
  @property name - Display name of the directory
  @property isArchived - Soft delete flag
  @property organization - The parent organization
  @property workspaces - Workspaces assigned to this directory
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          is_archived: boolean(),
          knowledge_graph_id: String.t(),
          viewer_access_join: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          taxonomy_context_delivery: Formbricks.TaxonomyContextDelivery.t() | nil,
          workspaces: [Formbricks.FeedbackDirectoryWorkspace.t()],
          feedback_sources: [Formbricks.FeedbackSource.t()],
          charts: [Formbricks.Chart.t()],
          viewer_access_conditions: [Formbricks.FeedbackDirectoryViewerCondition.t()]
        }

  schema "FeedbackDirectory" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:is_archived, :boolean, default: false, source: :isArchived)
    # Retained when the dataset loses its last workspace; defaults only on creation.
    field(:knowledge_graph_id, :string, read_after_writes: true, source: :knowledgeGraphId)
    # How the Dashboard Viewer access conditions combine: every one ("all") or at least one ("any").
    field(:viewer_access_join, Ecto.Enum, values: [:all, :any], default: :all, source: :viewerAccessJoin)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_one(:taxonomy_context_delivery, Formbricks.TaxonomyContextDelivery, foreign_key: :feedback_directory_id, references: :id)
    has_many(:workspaces, Formbricks.FeedbackDirectoryWorkspace, foreign_key: :feedback_directory_id, references: :id)
    has_many(:feedback_sources, Formbricks.FeedbackSource, foreign_key: :feedback_directory_id, references: :id)
    has_many(:charts, Formbricks.Chart, foreign_key: :feedback_directory_id, references: :id)
    # Dashboard Viewer access (ENG-7476, ADR-0061): with no conditions, Dashboard Viewers see every record.
    has_many(:viewer_access_conditions, Formbricks.FeedbackDirectoryViewerCondition, foreign_key: :feedback_directory_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end