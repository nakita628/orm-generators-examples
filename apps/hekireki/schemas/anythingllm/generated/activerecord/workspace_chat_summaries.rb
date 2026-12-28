class WorkspaceChatSummaries < ApplicationRecord
  attribute :chat_count, default: 0
  attribute :original_tokens, default: 0
  attribute :summary_tokens, default: 0
  attribute :created_at, PrismaDateTime.new, default: -> { Time.current }

  validates :summary, presence: true
  validates :last_chat_id, presence: true

  belongs_to :workspace, class_name: "Workspaces", inverse_of: :workspace_chat_summaries
  belongs_to :thread, class_name: "WorkspaceThreads", optional: true, inverse_of: :workspace_chat_summaries
  belongs_to :user, class_name: "Users", optional: true, inverse_of: :workspace_chat_summaries
end
