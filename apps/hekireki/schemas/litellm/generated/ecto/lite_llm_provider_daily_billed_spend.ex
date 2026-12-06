defmodule LiteLLM.LiteLLMProviderDailyBilledSpend do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          provider: String.t(),
          date: String.t(),
          billed_spend: float(),
          scope: String.t(),
          fetched_at: DateTime.t()
        }

  schema "LiteLLM_ProviderDailyBilledSpend" do
    field(:provider, :string, primary_key: true)
    field(:date, :string, primary_key: true)
    field(:billed_spend, :float)
    field(:scope, :string)
    field(:fetched_at, LiteLLM.PrismaDateTime, autogenerate: true)
  end
end