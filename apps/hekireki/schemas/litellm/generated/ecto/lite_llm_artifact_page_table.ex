defmodule LiteLLM.LiteLLMArtifactPageTable do
  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          artifact_id: String.t(),
          content: String.t(),
          artifact: LiteLLM.LiteLLMArtifactTable.t() | nil
        }

  schema "LiteLLM_ArtifactPageTable" do
    field(:content, :string, source: :html)
    field(:artifact_id, :string, primary_key: true)
    belongs_to(:artifact, LiteLLM.LiteLLMArtifactTable, foreign_key: :artifact_id, define_field: false, type: :string)
  end
end