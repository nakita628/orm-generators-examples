defmodule LangWatch.BlockedSeatChange do
  @moduledoc """
  A seat change billing refused because the organization held two live subscriptions,
  kept until the admin who tried is told once that billing works again.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          user_id: String.t(),
          attempt: map() | list() | String.t() | number() | boolean(),
          seats: integer(),
          notified_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "BlockedSeatChange" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:user_id, :string, source: :userId)
    # What was tried: { kind: "role_change", memberName, role } or { kind: "seat_purchase", seats }.
    field(:attempt, LangWatch.PrismaJson)
    # The seats the change needs beyond the plan's current ones.
    field(:seats, :integer)
    # When the admin was emailed; null while the change still waits.
    field(:notified_at, LangWatch.PrismaDateTime, source: :notifiedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end