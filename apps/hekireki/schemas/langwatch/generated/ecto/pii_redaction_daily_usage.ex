defmodule LangWatch.PiiRedactionDailyUsage do
  @moduledoc """
  PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
  outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
  The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          day: Date.t(),
          organization_id: String.t(),
          use: String.t(),
          outcome: String.t(),
          batches: integer(),
          texts: integer(),
          characters: integer(),
          calls: integer(),
          held_texts: integer(),
          held_calls: integer(),
          oversized_batches: integer(),
          free_characters: integer(),
          free_cost_nano_usd: integer(),
          updated_at: DateTime.t()
        }

  schema "PiiRedactionDailyUsage" do
    field(:day, LangWatch.PrismaDate, primary_key: true)
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    field(:use, :string, primary_key: true)
    field(:outcome, :string, primary_key: true)
    field(:batches, :integer, default: 0)
    field(:texts, :integer, default: 0)
    field(:characters, :integer, default: 0)
    field(:calls, :integer, default: 0)
    field(:held_texts, :integer, default: 0, source: :heldTexts)
    field(:held_calls, :integer, default: 0, source: :heldCalls)
    field(:oversized_batches, :integer, default: 0, source: :oversizedBatches)
    field(:free_characters, :integer, default: 0, source: :freeCharacters)
    field(:free_cost_nano_usd, :integer, default: 0, source: :freeCostNanoUsd)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end