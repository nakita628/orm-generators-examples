defmodule LangWatch.PiiModelFinancing do
  @moduledoc """
  An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
  of its admins accepted paying instead, whether staff keep it free whatever its admins change,
  and the last month operators heard its cap was reached.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          organization_id: String.t(),
          ended_at: DateTime.t() | nil,
          ended_by_user_id: String.t() | nil,
          kept_free: boolean(),
          cap_noticed_month: Date.t() | nil,
          checks_free_monthly_nano_usd: integer() | nil,
          checks_maximum_nano_usd: integer() | nil,
          checks_noticed_month: Date.t() | nil,
          checks_noticed_maximum_nano_usd: integer() | nil,
          checks_noticed_charged: boolean() | nil,
          updated_at: DateTime.t()
        }

  schema "PiiModelFinancing" do
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    field(:ended_at, LangWatch.PrismaDateTime, source: :endedAt)
    field(:ended_by_user_id, :string, source: :endedByUserId)
    field(:kept_free, :boolean, default: false, source: :keptFree)
    field(:cap_noticed_month, LangWatch.PrismaDate, source: :capNoticedMonth)
    # Staff keep PII checks free up to this much a month at list price; null when not.
    field(:checks_free_monthly_nano_usd, :integer, source: :checksFreeMonthlyNanoUsd)
    # The monthly maximum staff set on PII checks; null for the default.
    field(:checks_maximum_nano_usd, :integer, source: :checksMaximumNanoUsd)
    # The last maximum notice sent for checks, kept as capNoticedMonth is.
    field(:checks_noticed_month, LangWatch.PrismaDate, source: :checksNoticedMonth)
    # The maximum that notice named, and whether the checks were paid for; another has its own.
    field(:checks_noticed_maximum_nano_usd, :integer, source: :checksNoticedMaximumNanoUsd)
    field(:checks_noticed_charged, :boolean, source: :checksNoticedCharged)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end