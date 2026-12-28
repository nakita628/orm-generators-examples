defmodule LiteLLM.LiteLLMChatUIConversation do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          owner: String.t(),
          title: String.t(),
          default_model: String.t() | nil,
          a2a_agent_id: String.t() | nil,
          pinned: boolean(),
          archived: boolean(),
          revision: integer(),
          a2a_context_id: String.t() | nil,
          a2a_task_id: String.t() | nil,
          active: map() | list() | String.t() | number() | boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          messages: [LiteLLM.LiteLLMChatUIMessage.t()]
        }

  schema "LiteLLM_ChatUIConversation" do
    field(:id, :string, primary_key: true)
    field(:owner, :string)
    field(:title, :string)
    field(:default_model, :string)
    field(:a2a_agent_id, :string)
    field(:pinned, :boolean, default: false)
    field(:archived, :boolean, default: false)
    field(:revision, :integer, default: 0)
    field(:a2a_context_id, :string)
    field(:a2a_task_id, :string)
    field(:active, LiteLLM.PrismaJson)
    has_many(:messages, LiteLLM.LiteLLMChatUIMessage, foreign_key: :conversation_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end