# Per-organization choice of whether a remote MCP write tool asks for confirmation. No row means ASK.
class McpToolPolicy < ApplicationRecord
  self.table_name = "McpToolPolicy"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :mode, { ask: "ASK", skip: "SKIP" }, validate: true

  validates :toolName, presence: true, uniqueness: { scope: :organizationId }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :mcp_tool_policies
  belongs_to :updated_by, class_name: "User", foreign_key: "updatedById", optional: true, inverse_of: :mcp_tool_policies
end
