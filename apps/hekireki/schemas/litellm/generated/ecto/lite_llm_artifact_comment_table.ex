defmodule LiteLLM.LiteLLMArtifactCommentTable do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          artifact_id: String.t(),
          comment_id: String.t(),
          parent_id: String.t() | nil,
          body: String.t() | nil,
          content_hash: String.t() | nil,
          quote_start: integer() | nil,
          quote_end: integer() | nil,
          quote: String.t() | nil,
          resolved: boolean(),
          inserted_at: DateTime.t(),
          artifact: LiteLLM.LiteLLMArtifactTable.t() | nil,
          author: LiteLLM.LiteLLMUserTable.t() | nil
        }

  schema "LiteLLM_ArtifactCommentTable" do
    field(:comment_id, :string, primary_key: true, autogenerate: {Ecto.UUID, :generate, []})
    field(:parent_id, :string)
    field(:body, :string)
    field(:content_hash, :string)
    field(:quote_start, :integer)
    field(:quote_end, :integer)
    field(:quote, :string)
    field(:resolved, :boolean, default: false)
    field(:artifact_id, :string, primary_key: true)
    belongs_to(:artifact, LiteLLM.LiteLLMArtifactTable, foreign_key: :artifact_id, define_field: false, type: :string)
    belongs_to(:author, LiteLLM.LiteLLMUserTable, foreign_key: :user_id, type: :string, references: :user_id)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end