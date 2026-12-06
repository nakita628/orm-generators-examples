class Group < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :source, { scim: "SCIM", manual: "MANUAL" }, validate: true

  validates :display_name, presence: true

  belongs_to :organization, foreign_key: "org_id", inverse_of: :groups
  has_many :members, class_name: "GroupMembership", inverse_of: :group, dependent: :destroy
  has_many :role_assignments, dependent: :destroy
  has_many :gateway_spend_limits, dependent: :destroy
  has_many :gateway_guardrail_assignments, dependent: :destroy
  has_many :gateway_model_access_policy_assignments, dependent: :destroy
end
