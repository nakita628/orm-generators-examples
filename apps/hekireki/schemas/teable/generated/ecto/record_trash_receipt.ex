defmodule Teable.RecordTrashReceipt do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          table_id: String.t(),
          action_id: String.t(),
          deletion_id: String.t(),
          record_id: String.t(),
          outcome: String.t(),
          created_time: DateTime.t()
        }

  schema "record_trash_receipt" do
    field(:table_id, :string, primary_key: true)
    field(:action_id, :string, primary_key: true)
    field(:deletion_id, :string, primary_key: true)
    field(:record_id, :string, primary_key: true)
    field(:outcome, :string)
    field(:created_time, Teable.PrismaDateTime, autogenerate: true)
  end
end