defmodule LiteLLM.LiteLLMBudgetScope do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}, source: :scope_id}
  @foreign_key_type :string
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          anchor_type: String.t(),
          anchor_id: String.t(),
          match: map() | list() | String.t() | number() | boolean(),
          group_by: [String.t()],
          created_by: String.t(),
          updated_by: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          budget: LiteLLM.LiteLLMBudgetTable.t() | nil
        }

  schema "LiteLLM_BudgetScope" do
    field(:anchor_type, :string)
    field(:anchor_id, :string)
    field(:match, LiteLLM.PrismaJson)
    field(:group_by, {:array, :string})
    field(:created_by, :string)
    field(:updated_by, :string)
    belongs_to(:budget, LiteLLM.LiteLLMBudgetTable, foreign_key: :budget_id)
    timestamps(inserted_at_source: :created_at)
  end
end