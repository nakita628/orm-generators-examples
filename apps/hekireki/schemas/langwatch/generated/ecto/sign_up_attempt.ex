defmodule LangWatch.SignUpAttempt do
  @moduledoc """
  One sign-up screening's personal details and verdict (ADR-223), by the screening id the
  SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
  any tenant exists. Owned by the organization module.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          screening_id: String.t(),
          email: String.t(),
          name: String.t() | nil,
          door: String.t(),
          decision: String.t(),
          decided_by: String.t(),
          signal_ids: [String.t()],
          under_review: boolean(),
          user_id: String.t() | nil,
          announcement: String.t() | nil,
          review: String.t() | nil,
          company_name: String.t() | nil,
          company_series_key: String.t() | nil,
          company_folded_name: String.t() | nil,
          runner_decision: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "SignUpAttempt" do
    field(:screening_id, :string, primary_key: true, source: :screeningId)
    # Trimmed and lowercased.
    field(:email, :string)
    field(:name, :string)
    # `social`, `passkey`, `email`, `existing` or `company`.
    field(:door, :string)
    # `allow`, `refuse` or `unsure`: what the screening decided, refused or not.
    field(:decision, :string)
    # `let_in`, `hard_rule`, `series`, `score` or `model`.
    field(:decided_by, :string, source: :decidedBy)
    field(:signal_ids, {:array, :string}, source: :signalIds)
    field(:under_review, :boolean, default: false, source: :underReview)
    # The account the door wrote after this screening; null until it is written.
    field(:user_id, :string, source: :userId)
    # How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then.
    field(:announcement, :string)
    # How staff settled it: `accepted` or `switched_off`; null while open.
    field(:review, :string)
    # The company created or renamed, on the `company` door only (ADR-223 decision 8).
    field(:company_name, :string, source: :companyName)
    # The company name folded with each run of digits read as `#`: what a series check matches on.
    field(:company_series_key, :string, source: :companySeriesKey)
    # The company name folded the same way, digits kept: the same name is no look-alike of itself.
    field(:company_folded_name, :string, source: :companyFoldedName)
    # `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
    # none, which the runner gate reads; null otherwise (ADR-223).
    field(:runner_decision, :string, source: :runnerDecision)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end