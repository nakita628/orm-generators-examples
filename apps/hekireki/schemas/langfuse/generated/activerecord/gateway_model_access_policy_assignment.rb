class GatewayModelAccessPolicyAssignment < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :scope, { organization: "ORGANIZATION", group: "GROUP", user: "USER", api_key: "API_KEY" }, prefix: true,
                                                                                                   validate: true

  belongs_to :policy, class_name: "GatewayModelAccessPolicy", inverse_of: :assignments
  belongs_to :organization, inverse_of: :gateway_model_access_policy_assignments
  belongs_to :api_key, optional: true, inverse_of: :gateway_model_access_policy_assignments
  belongs_to :user, optional: true, inverse_of: :gateway_model_access_policy_assignments
  belongs_to :group, optional: true, inverse_of: :gateway_model_access_policy_assignments
end
