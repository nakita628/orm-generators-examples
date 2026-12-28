defmodule Formbricks.InstanceSetupToken do
  @moduledoc """
  Singleton row holding the generated setup token of an instance that has not been set up yet (ENG-7531).

  The first replica to boot inserts it and the others read it, so all of them print and accept the same
  token. Encrypted with `ENCRYPTION_KEY`. Deleted in the transaction that writes {@link InstanceSetup};
  it can't be a column there, because the existence of that row means setup is done. Unused when the
  operator sets `SETUP_TOKEN`.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          encrypted_token: String.t(),
          inserted_at: DateTime.t()
        }

  schema "InstanceSetupToken" do
    field(:id, :string, primary_key: true, default: "instance")
    field(:encrypted_token, :string, source: :encryptedToken)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end