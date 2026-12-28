defmodule Teable.RecordTrashMember do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          operation_id: String.t(),
          record_id: String.t(),
          table_id: String.t(),
          created_time: DateTime.t(),
          operation: Teable.TableTrash.t() | nil
        }

  schema "record_trash_member" do
    field(:record_id, :string, primary_key: true)
    field(:table_id, :string)
    field(:created_time, Teable.PrismaDateTime, autogenerate: true)
    field(:operation_id, :string, primary_key: true)
    belongs_to(:operation, Teable.TableTrash, foreign_key: :operation_id, define_field: false, type: :string)
  end
end