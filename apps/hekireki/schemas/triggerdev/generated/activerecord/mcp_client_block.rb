# An OAuth client blocked from an organization's MCP access, for one member or for everyone.
# scopeKey is the userId for CONNECTION and "*" for ORGANIZATION_CLIENT (a CHECK enforces it).
class McpClientBlock < ApplicationRecord
  self.table_name = "McpClientBlock"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt

  enum :scope, { connection: "CONNECTION", organization_client: "ORGANIZATION_CLIENT" }, prefix: true, validate: true

  validates :scopeKey, presence: true, uniqueness: { scope: [ :organizationId, :oauthClientId ] }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :mcp_client_blocks
  belongs_to :user, foreign_key: "userId", optional: true, inverse_of: :mcp_client_blocks
  belongs_to :oauth_client, class_name: "OAuthClient", foreign_key: "oauthClientId", inverse_of: :mcp_client_blocks
  belongs_to :blocked_by, class_name: "User", foreign_key: "blockedById", optional: true,
                          inverse_of: :mcp_client_blocks_made
end
