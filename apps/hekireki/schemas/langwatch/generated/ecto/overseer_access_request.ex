defmodule LangWatch.OverseerAccessRequest do
  @moduledoc """
  An admin asked for overseer access to the organization's personal projects (modules/organization/
  specs/overseer-access-request.feature). One row per organization; it never turns access on.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          organization_id: String.t(),
          requested_by_user_id: String.t(),
          reason: String.t() | nil,
          requested_at: DateTime.t(),
          staff_notified_at: DateTime.t() | nil
        }

  schema "OverseerAccessRequest" do
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    field(:requested_by_user_id, :string, source: :requestedByUserId)
    field(:reason, :string)
    field(:requested_at, LangWatch.PrismaDateTime, source: :requestedAt)
    # When LangWatch staff were told; null while they were not.
    field(:staff_notified_at, LangWatch.PrismaDateTime, source: :staffNotifiedAt)
  end
end