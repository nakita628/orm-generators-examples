defmodule Shelf.ProblemReport do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Shelf.PrismaDateTime, autogenerate: {Shelf.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          content: String.t(),
          resolved_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          asset: Shelf.Asset.t() | nil,
          organization: Shelf.Organization.t() | nil,
          reporter: Shelf.User.t() | nil,
          resolved_by: Shelf.User.t() | nil,
          note: Shelf.Note.t() | nil
        }

  schema "ProblemReport" do
    field(:id, :string, primary_key: true)
    field(:content, :string)
    field(:resolved_at, Shelf.PrismaDateTime, source: :resolvedAt)
    field(:asset_id, :string, source: :assetId)
    field(:organization_id, :string, source: :organizationId)
    field(:reporter_id, :string, source: :reporterId)
    field(:resolved_by_id, :string, source: :resolvedById)
    field(:note_id, :string, source: :noteId)
    belongs_to(:asset, Shelf.Asset, foreign_key: :asset_id, define_field: false, type: :string)
    belongs_to(:organization, Shelf.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    belongs_to(:reporter, Shelf.User, foreign_key: :reporter_id, define_field: false, type: :string)
    belongs_to(:resolved_by, Shelf.User, foreign_key: :resolved_by_id, define_field: false, type: :string)
    belongs_to(:note, Shelf.Note, foreign_key: :note_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end