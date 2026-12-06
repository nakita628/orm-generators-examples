defmodule LangWatch.SignUpReview do
  @moduledoc """
  Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
  spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
  sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          user_id: String.t(),
          screening_id: String.t(),
          decision: String.t(),
          under_review: boolean(),
          settled_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "SignUpReview" do
    field(:user_id, :string, primary_key: true, source: :userId)
    # The screening that decided it: at sign-up, or at the account's first gated door.
    field(:screening_id, :string, source: :screeningId)
    # That screening's verdict: allow, unsure or refuse.
    field(:decision, :string)
    field(:under_review, :boolean, source: :underReview)
    # When an operator or an agent accepted it; null while it waits or when it never waited.
    field(:settled_at, LangWatch.PrismaDateTime, source: :settledAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end