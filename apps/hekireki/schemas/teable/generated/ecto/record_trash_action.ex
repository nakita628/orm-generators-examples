defmodule Teable.RecordTrashAction do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          table_id: String.t(),
          id: String.t(),
          sequence: integer(),
          kind: String.t(),
          actor_id: String.t(),
          window_id: String.t() | nil,
          state: String.t(),
          fence: String.t() | nil,
          lease_until: DateTime.t() | nil,
          finished_at: DateTime.t() | nil,
          result: map() | list() | String.t() | number() | boolean() | nil
        }

  schema "record_trash_action" do
    field(:table_id, :string, primary_key: true)
    field(:id, :string, primary_key: true)
    field(:sequence, :integer)
    field(:kind, :string)
    field(:actor_id, :string)
    field(:window_id, :string)
    field(:state, :string)
    field(:fence, :string)
    field(:lease_until, Teable.PrismaDateTime)
    field(:finished_at, Teable.PrismaDateTime)
    field(:result, Teable.PrismaJson)
  end
end