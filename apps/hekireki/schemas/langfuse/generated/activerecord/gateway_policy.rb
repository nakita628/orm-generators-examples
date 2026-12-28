class GatewayPolicy < ApplicationRecord
  self.inheritance_column = nil
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :config, default: -> { JSON.parse("{}") }

  enum :type, { model_access: "MODEL_ACCESS", model_rate_limit: "MODEL_RATE_LIMIT", mcp_access: "MCP_ACCESS" },
       validate: true

  validates :id, uniqueness: { scope: :type }
  validates :name, presence: true, uniqueness: { scope: %i[organization_id type] }

  belongs_to :organization, inverse_of: :gateway_policies
  belongs_to :created_by_user, class_name: "User", foreign_key: "created_by", optional: true,
                               inverse_of: :gateway_policies_created
  has_many :assignments, class_name: "GatewayPolicyAssignment", foreign_key: %i[policy_id policy_type],
                         primary_key: %i[id type], inverse_of: :policy, dependent: :destroy
end
