class GatewayPolicyAssignment < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :policy_type, { model_access: "MODEL_ACCESS", model_rate_limit: "MODEL_RATE_LIMIT", mcp_access: "MCP_ACCESS" },
       validate: true
  enum :scope, { organization: "ORGANIZATION", group: "GROUP", user: "USER", api_key: "API_KEY" }, prefix: true,
                                                                                                   validate: true

  belongs_to :policy, class_name: "GatewayPolicy", foreign_key: %i[policy_id policy_type], primary_key: %i[id type],
                      inverse_of: :assignments
  belongs_to :organization, inverse_of: :gateway_policy_assignments
  belongs_to :api_key, optional: true, inverse_of: :gateway_policy_assignments
  belongs_to :user, optional: true, inverse_of: :gateway_policy_assignments
  belongs_to :group, optional: true, inverse_of: :gateway_policy_assignments
end
