class GatewayModelAccessPolicy < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :allowed_models, default: -> { JSON.parse("[]") }
  attribute :only_priced_models, default: false
  attribute :allow_fast_mode, default: true

  enum :max_reasoning_level, { minimal: "MINIMAL", low: "LOW", medium: "MEDIUM", high: "HIGH", xhigh: "XHIGH", max: "MAX" },
       prefix: true, validate: { allow_nil: true }

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  belongs_to :organization, inverse_of: :gateway_model_access_policies
  belongs_to :created_by_user, class_name: "User", foreign_key: "created_by", optional: true,
                               inverse_of: :gateway_model_access_policies_created
  has_many :assignments, class_name: "GatewayModelAccessPolicyAssignment", foreign_key: "policy_id", inverse_of: :policy,
                         dependent: :destroy
end
