defmodule Langfuse.EncryptionKey do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          version: integer(),
          wrapped_key: binary(),
          provider: String.t(),
          kek_ref: String.t(),
          status: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "encryption_keys" do
    field(:id, :string, primary_key: true)
    field(:version, :integer)
    field(:wrapped_key, :binary)
    field(:provider, :string)
    field(:kek_ref, :string)
    field(:status, Ecto.Enum, values: [:ACTIVE, :DECRYPT_ONLY], default: :ACTIVE)
    timestamps(inserted_at_source: :created_at)
  end
end