defmodule LiteLLM.LiteLLMOrganizationBudgetEmail do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          organization_id: String.t(),
          period: String.t(),
          percentage: String.t(),
          budget_reset_at: DateTime.t() | nil,
          spend: float(),
          max_budget: float(),
          pending: [String.t()],
          next_attempt_at: DateTime.t() | nil,
          attempt: integer(),
          organization: LiteLLM.LiteLLMOrganizationTable.t() | nil
        }

  schema "LiteLLM_OrganizationBudgetEmail" do
    field(:period, :string, primary_key: true)
    field(:percentage, :string, primary_key: true)
    field(:budget_reset_at, LiteLLM.PrismaDateTime)
    field(:spend, :float)
    field(:max_budget, :float)
    field(:pending, {:array, :string})
    field(:next_attempt_at, LiteLLM.PrismaDateTime, autogenerate: true)
    field(:attempt, :integer, default: 0)
    field(:organization_id, :string, primary_key: true)
    belongs_to(:organization, LiteLLM.LiteLLMOrganizationTable, foreign_key: :organization_id, define_field: false, type: :string)
  end
end