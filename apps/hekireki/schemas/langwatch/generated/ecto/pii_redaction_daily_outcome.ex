defmodule LangWatch.PiiRedactionDailyOutcome do
  @moduledoc """
  Strict batches routed to the PII redaction model, per UTC day, organization and outcome, owned
  by data-privacy: "ok" or "held" when the model answered, else the reason it fell back to Presidio.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          day: Date.t(),
          organization_id: String.t(),
          outcome: String.t(),
          batches: integer(),
          updated_at: DateTime.t()
        }

  schema "PiiRedactionDailyOutcome" do
    field(:day, LangWatch.PrismaDate, primary_key: true)
    field(:organization_id, :string, primary_key: true, source: :organizationId)
    field(:outcome, :string, primary_key: true)
    field(:batches, :integer, default: 0)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end