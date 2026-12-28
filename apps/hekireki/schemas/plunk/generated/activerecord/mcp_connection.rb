# An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
# project still applies on top, and is checked on every request.
#
# allProjects:: allProjects includes projects the user joins or creates later. Otherwise only `projects`.
class McpConnection < ApplicationRecord
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :allProjects, default: false
  attribute :readOnly, default: false
  attribute :canCreateProjects, default: false
  alias_attribute :created_at, :createdAt

  validates :grantId, presence: true, uniqueness: true
  validates :clientId, presence: true
  validates :clientName, presence: true

  belongs_to :user, foreign_key: "userId", inverse_of: :mcp_connections
  has_many :projects, class_name: "McpConnectionProject", foreign_key: "connectionId", inverse_of: :connection,
                      dependent: :destroy
end
