defmodule SuperProductivity.Invite do
  @moduledoc """
  Sign-up link the owner of a server without SMTP creates; see
  src/private-install/private-install.store.ts. Redeeming deletes the row.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          token_hash: String.t(),
          created_at: integer(),
          expires_at: integer(),
          user: SuperProductivity.User.t() | nil
        }

  schema "invites" do
    field(:id, :string, primary_key: true)
    field(:token_hash, :string)
    field(:created_at, :integer)
    field(:expires_at, :integer)
    belongs_to(:user, SuperProductivity.User, foreign_key: :created_by)
  end
end