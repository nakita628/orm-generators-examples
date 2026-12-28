class GatewayMcpServer < ApplicationRecord
  self.inheritance_column = nil
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :type, { remote: "REMOTE", virtual: "VIRTUAL" }, default: :remote, validate: true
  enum :auth_type, { none: "NONE", api_key_shared: "API_KEY_SHARED", api_key_user: "API_KEY_USER", oauth_user: "OAUTH_USER", oauth_client_credentials: "OAUTH_CLIENT_CREDENTIALS" },
       default: :none, prefix: true, validate: true

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  belongs_to :organization, inverse_of: :gateway_mcp_servers
  belongs_to :created_by_user, class_name: "User", foreign_key: "created_by", optional: true,
                               inverse_of: :gateway_mcp_servers_created
  has_many :user_credentials, class_name: "GatewayMcpUserCredential", foreign_key: "server_id", inverse_of: :server,
                              dependent: :destroy
end
