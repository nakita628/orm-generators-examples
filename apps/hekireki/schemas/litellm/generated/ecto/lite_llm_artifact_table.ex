defmodule LiteLLM.LiteLLMArtifactTable do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}, source: :artifact_id}
  @foreign_key_type :string
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          title: String.t(),
          visibility: String.t(),
          format: String.t(),
          storage_url: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          owner: LiteLLM.LiteLLMUserTable.t() | nil,
          team: LiteLLM.LiteLLMTeamTable.t() | nil,
          shares: [LiteLLM.LiteLLMArtifactShareTable.t()],
          pages: [LiteLLM.LiteLLMArtifactPageTable.t()],
          comments: [LiteLLM.LiteLLMArtifactCommentTable.t()]
        }

  schema "LiteLLM_ArtifactTable" do
    field(:title, :string)
    field(:visibility, :string, default: "private")
    field(:format, :string, default: "html")
    field(:storage_url, :string)
    belongs_to(:owner, LiteLLM.LiteLLMUserTable, foreign_key: :user_id, references: :user_id)
    belongs_to(:team, LiteLLM.LiteLLMTeamTable, foreign_key: :team_id)
    has_many(:shares, LiteLLM.LiteLLMArtifactShareTable, foreign_key: :artifact_id)
    has_many(:pages, LiteLLM.LiteLLMArtifactPageTable, foreign_key: :artifact_id)
    has_many(:comments, LiteLLM.LiteLLMArtifactCommentTable, foreign_key: :artifact_id)
    timestamps(inserted_at_source: :created_at)
  end
end