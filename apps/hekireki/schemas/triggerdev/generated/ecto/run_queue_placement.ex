defmodule Trigger.RunQueuePlacement do
  @moduledoc """
  Run-queue partition of each environment placed away from today's node (partition 0).
  No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
  A row is created by a unique insert and changed only by
  compare-and-set on `epoch`.
  No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
  environment is placed before its API key can reach any process. A row turns STABLE
  only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
  rows left in PLACING, including ones whose environment was never created.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          environment_id: String.t(),
          organization_id: String.t(),
          partition: integer(),
          epoch: integer(),
          state: atom(),
          reason: atom(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "RunQueuePlacement" do
    field(:environment_id, :string, primary_key: true, source: :environmentId)
    field(:organization_id, :string, source: :organizationId)
    field(:partition, :integer)
    field(:epoch, :integer, default: 1)
    field(:state, Ecto.Enum, values: [:PLACING, :STABLE, :MOVING, :RETIRED])
    field(:reason, Ecto.Enum, values: [:ENV_PIN, :ORG_PIN, :REBALANCE, :DEFAULT_RULE])
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end