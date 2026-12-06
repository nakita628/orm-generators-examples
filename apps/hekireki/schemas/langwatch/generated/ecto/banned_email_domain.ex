defmodule LangWatch.BannedEmailDomain do
  @moduledoc """
  A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
  at sign-up as a throwaway address. Platform-wide; owned by the organization module.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          domain: String.t(),
          reason: String.t() | nil,
          banned_by_id: String.t(),
          via: String.t(),
          staff_access_request_id: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "BannedEmailDomain" do
    field(:id, :string, primary_key: true)
    # Lowercase, no leading `@` or dot, at least two labels.
    field(:domain, :string)
    field(:reason, :string)
    # The operator who banned it, or who approved the agent that did.
    field(:banned_by_id, :string, source: :bannedById)
    # `ops` (the Ops screen) or `agent` (an approved staff access session).
    field(:via, :string, default: "ops")
    # The staff access request an agent's ban ran under.
    field(:staff_access_request_id, :string, source: :staffAccessRequestId)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end