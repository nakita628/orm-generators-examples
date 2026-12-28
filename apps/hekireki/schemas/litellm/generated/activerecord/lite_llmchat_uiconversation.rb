class LiteLLMChatUIConversation < ApplicationRecord
  self.table_name = "LiteLLM_ChatUIConversation"

  attribute :pinned, default: false
  attribute :archived, default: false
  attribute :revision, default: 0

  validates :owner, presence: true
  validates :title, presence: true

  has_many :messages, class_name: "LiteLLMChatUIMessage", foreign_key: "conversation_id", inverse_of: :conversation,
                      dependent: :destroy
end
