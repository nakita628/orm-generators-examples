defmodule Formbricks.ContactDirectory do
  @moduledoc """
  An organization-level home for contacts, their attribute keys and segments. Workspaces link to one
  directory (or none); several workspaces can share one.

  @property name - Required, unique per organization. The 6.3 migration names each directory after its
  workspace.
  @property matchingKey - How a contact is matched: email or userId. Chosen at creation, never changed.
  @property isArchived - An archived directory has no workspaces and keeps its contacts out of view. Only
  an explicit archive sets it; an active directory may have no workspaces (ADR 0064).
  @property workspaces - Workspaces that use this directory. Removing or deleting the last one leaves the
  directory active.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          matching_key: atom(),
          is_archived: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          workspaces: [Formbricks.Workspace.t()],
          contacts: [Formbricks.Contact.t()],
          attribute_keys: [Formbricks.ContactAttributeKey.t()],
          segments: [Formbricks.Segment.t()]
        }

  schema "ContactDirectory" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:matching_key, Ecto.Enum, values: [:email, :userId], source: :matchingKey)
    field(:is_archived, :boolean, default: false, source: :isArchived)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_many(:workspaces, Formbricks.Workspace, foreign_key: :contact_directory_id, references: :id)
    has_many(:contacts, Formbricks.Contact, foreign_key: :directory_id, references: :id)
    has_many(:attribute_keys, Formbricks.ContactAttributeKey, foreign_key: :directory_id, references: :id)
    has_many(:segments, Formbricks.Segment, foreign_key: :directory_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end