class LiteLLMChatUIMessage < ApplicationRecord
  self.table_name = "LiteLLM_ChatUIMessage"
  self.primary_key = %w[conversation_id seq]

  validates :id, presence: true
  validates :role, presence: true
  validates :parts, exclusion: { in: [ nil ] }
  validates :status, presence: true

  belongs_to :conversation, class_name: "LiteLLMChatUIConversation", inverse_of: :messages
end
