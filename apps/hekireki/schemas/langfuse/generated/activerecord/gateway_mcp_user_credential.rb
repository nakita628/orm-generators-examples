class GatewayMcpUserCredential < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :organization_id, uniqueness: { scope: %i[server_id user_id] }
  validates :encrypted_credential, presence: true

  belongs_to :organization, inverse_of: :gateway_mcp_user_credentials
  belongs_to :server, class_name: "GatewayMcpServer", inverse_of: :user_credentials
  belongs_to :user, inverse_of: :gateway_mcp_user_credentials
end
