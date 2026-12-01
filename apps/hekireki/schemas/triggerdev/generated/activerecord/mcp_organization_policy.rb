# Per-organization switches for remote MCP access. No row means everything is allowed.
class McpOrganizationPolicy < ApplicationRecord
  self.table_name = "McpOrganizationPolicy"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  attribute :allowMcp, default: true
  attribute :allowConnections, default: true
  attribute :allowPersonalTokens, default: true
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, uniqueness: true

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :mcp_policy
  belongs_to :updated_by, class_name: "User", foreign_key: "updatedById", optional: true,
                          inverse_of: :mcp_policies_updated
end
