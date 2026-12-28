defmodule Formbricks.KnowledgeGraph do
  @moduledoc """
  Organization-owned business context. A revision is a complete snapshot, never a partial import.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          revision: integer(),
          document: map() | list() | String.t() | number() | boolean(),
          is_default: boolean(),
          creation_key: String.t() | nil,
          creation_hash: String.t() | nil,
          archived_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          revisions: [Formbricks.KnowledgeGraphRevision.t()]
        }

  schema "KnowledgeGraph" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:revision, :integer, default: 1)
    field(:document, Formbricks.PrismaJson, default: %{"schemaVersion" => 1, "sections" => []})
    field(:is_default, :boolean, default: false, source: :isDefault)
    field(:creation_key, :string, source: :creationKey)
    field(:creation_hash, :string, source: :creationHash)
    field(:archived_at, Formbricks.PrismaDateTime, source: :archivedAt)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_many(:revisions, Formbricks.KnowledgeGraphRevision, foreign_key: :graph_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end