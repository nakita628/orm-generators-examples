defmodule LiteLLM.LiteLLMRoleAssignment do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          user_id: String.t(),
          role_id: String.t(),
          assigned_by: String.t(),
          inserted_at: DateTime.t(),
          user: LiteLLM.LiteLLMUserTable.t() | nil
        }

  schema "LiteLLM_RoleAssignment" do
    field(:role_id, :string, primary_key: true)
    field(:assigned_by, :string)
    field(:user_id, :string, primary_key: true)
    belongs_to(:user, LiteLLM.LiteLLMUserTable, foreign_key: :user_id, define_field: false, type: :string, references: :user_id)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end