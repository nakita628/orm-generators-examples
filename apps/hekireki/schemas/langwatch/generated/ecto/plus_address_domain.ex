defmodule LangWatch.PlusAddressDomain do
  @moduledoc """
  The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          domain: String.t(),
          reason: String.t() | nil,
          allowed_by_id: String.t() | nil,
          via: String.t(),
          staff_access_request_id: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "PlusAddressDomain" do
    field(:id, :string, primary_key: true)
    # Lowercase ASCII, no leading `@` or dot, at least two labels.
    field(:domain, :string)
    field(:reason, :string)
    # The operator who allowed it, or who approved the agent that did; null for the seed.
    field(:allowed_by_id, :string, source: :allowedById)
    # `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration).
    field(:via, :string, default: "ops")
    # The staff access request an agent's change ran under.
    field(:staff_access_request_id, :string, source: :staffAccessRequestId)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end