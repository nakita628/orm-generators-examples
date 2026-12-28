defmodule LiteLLM.LiteLLMChatUIMessage do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          conversation_id: String.t(),
          seq: integer(),
          id: String.t(),
          role: String.t(),
          parts: map() | list() | String.t() | number() | boolean(),
          model: map() | list() | String.t() | number() | boolean() | nil,
          a2a_agent_id: String.t() | nil,
          status: String.t(),
          inserted_at: DateTime.t(),
          conversation: LiteLLM.LiteLLMChatUIConversation.t() | nil
        }

  schema "LiteLLM_ChatUIMessage" do
    field(:seq, :integer, primary_key: true)
    field(:id, :string)
    field(:role, :string)
    field(:parts, LiteLLM.PrismaJson)
    field(:model, LiteLLM.PrismaJson)
    field(:a2a_agent_id, :string)
    field(:status, :string)
    field(:conversation_id, :string, primary_key: true)
    belongs_to(:conversation, LiteLLM.LiteLLMChatUIConversation, foreign_key: :conversation_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end