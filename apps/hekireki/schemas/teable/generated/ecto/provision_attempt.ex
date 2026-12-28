defmodule Teable.ProvisionAttempt do
  @moduledoc """
  Durable ownership evidence for one in-flight v1 provisioning attempt.
  A stale row is the only proof the reconciler accepts that the writer which
  left a resource `pending` is gone; a `pending` resource without one has an
  unknown owner and is never converged automatically.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          resource_type: String.t(),
          resource_id: String.t(),
          base_id: String.t() | nil,
          attempt_id: String.t(),
          owner: String.t(),
          started_time: DateTime.t(),
          heartbeat_time: DateTime.t()
        }

  schema "provision_attempt" do
    field(:resource_type, :string, primary_key: true)
    field(:resource_id, :string, primary_key: true)
    field(:base_id, :string)
    field(:attempt_id, :string)
    field(:owner, :string)
    field(:started_time, Teable.PrismaDateTime, autogenerate: true)
    field(:heartbeat_time, Teable.PrismaDateTime, autogenerate: true)
  end
end