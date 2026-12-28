defmodule LiteLLM.LiteLLMArtifactShareTable do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          artifact_id: String.t(),
          user_id: String.t(),
          artifact: LiteLLM.LiteLLMArtifactTable.t() | nil,
          user: LiteLLM.LiteLLMUserTable.t() | nil
        }

  schema "LiteLLM_ArtifactShareTable" do
    field(:artifact_id, :string, primary_key: true)
    field(:user_id, :string, primary_key: true)
    belongs_to(:artifact, LiteLLM.LiteLLMArtifactTable, foreign_key: :artifact_id, define_field: false, type: :string)
    belongs_to(:user, LiteLLM.LiteLLMUserTable, foreign_key: :user_id, define_field: false, type: :string, references: :user_id)
  end
end