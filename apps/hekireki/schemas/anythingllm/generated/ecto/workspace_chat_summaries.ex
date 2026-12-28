defmodule AnythingLLM.WorkspaceChatSummaries do
  use Ecto.Schema

  @primary_key {:id, :id, autogenerate: true}
  @timestamps_opts [type: AnythingLLM.PrismaDateTime, autogenerate: {AnythingLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: integer(),
          summary: String.t(),
          last_chat_id: integer(),
          marker_chat_id: integer() | nil,
          chat_count: integer(),
          original_tokens: integer(),
          summary_tokens: integer(),
          inserted_at: DateTime.t(),
          workspace: AnythingLLM.Workspaces.t() | nil,
          thread: AnythingLLM.WorkspaceThreads.t() | nil,
          user: AnythingLLM.Users.t() | nil
        }

  schema "workspace_chat_summaries" do
    field(:summary, :string)
    field(:last_chat_id, :integer)
    field(:marker_chat_id, :integer)
    field(:chat_count, :integer, default: 0)
    field(:original_tokens, :integer, default: 0)
    field(:summary_tokens, :integer, default: 0)
    belongs_to(:workspace, AnythingLLM.Workspaces, foreign_key: :workspace_id)
    belongs_to(:thread, AnythingLLM.WorkspaceThreads, foreign_key: :thread_id)
    belongs_to(:user, AnythingLLM.Users, foreign_key: :user_id)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end