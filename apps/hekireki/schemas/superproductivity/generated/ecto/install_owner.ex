defmodule SuperProductivity.InstallOwner do
  @moduledoc """
  The owner of a server without SMTP: at most one row (the CHECK on
  `singleton` lives in the migration). Set at owner setup or by
  scripts/set-owner.ts; deleting the owner's account empties it.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          singleton: boolean(),
          user: SuperProductivity.User.t() | nil
        }

  schema "install_owner" do
    field(:singleton, :boolean, primary_key: true, default: true)
    belongs_to(:user, SuperProductivity.User, foreign_key: :user_id)
  end
end