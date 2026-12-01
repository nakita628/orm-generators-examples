defmodule Formbricks.Invite do
  @moduledoc """
  Represents pending invitations to join an organization.
  Used to manage the process of adding new users to an organization.
  Once accepted, invites are converted into memberships.

  @property id - Unique identifier for the invite
  @property email - Email address of the invited user
  @property name - Optional display name for the invited user
  @property organization - The organization sending the invite
  @property creator - The user who created the invite
  @property acceptor - The user who accepted the invite (if accepted)
  @property expiresAt - When the invite becomes invalid
  @property role - Intended role for the invited user
  @property teamIds - Teams the user will be added to upon acceptance
  """

  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          email: String.t(),
          name: String.t() | nil,
          expires_at: DateTime.t(),
          role: atom(),
          team_ids: [String.t()],
          inserted_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          creator: Formbricks.User.t() | nil,
          acceptor: Formbricks.User.t() | nil,
          attribute_values: [Formbricks.InviteAttributeValue.t()]
        }

  schema "Invite" do
    field(:email, :string)
    field(:name, :string)
    field(:expires_at, Formbricks.PrismaDateTime, source: :expiresAt)
    field(:role, Ecto.Enum, values: [:owner, :manager, :member, :billing, :dashboard_viewer], default: :member)
    field(:team_ids, {:array, :string}, source: :teamIds)
    field(:organization_id, :string, source: :organizationId)
    field(:creator_id, :string, source: :creatorId)
    field(:acceptor_id, :string, source: :acceptorId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false)
    belongs_to(:creator, Formbricks.User, foreign_key: :creator_id, define_field: false)
    belongs_to(:acceptor, Formbricks.User, foreign_key: :acceptor_id, define_field: false)
    has_many(:attribute_values, Formbricks.InviteAttributeValue, foreign_key: :invite_id)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end