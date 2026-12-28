defmodule LangWatch.ClickHouseServerMoveReport do
  @moduledoc """
  What each serving process follows of a move, stamped by the database's clock. A process that
  serves (the upgrade ledger's roster) with no report here does not follow moves.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          organization_id: String.t(),
          process_id: String.t(),
          number: integer(),
          earlier_writes: integer(),
          reported_at: DateTime.t()
        }

  schema "ClickHouseServerMoveReport" do
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    # The process id of the serving roster: `<host>:<pid>:<role>`.
    field(:process_id, :string, primary_key: true, source: :processId)
    field(:number, :integer)
    # Writes that started under an earlier number and still run.
    field(:earlier_writes, :integer, source: :earlierWrites)
    field(:reported_at, LangWatch.PrismaDateTime, autogenerate: true, source: :reportedAt)
  end
end