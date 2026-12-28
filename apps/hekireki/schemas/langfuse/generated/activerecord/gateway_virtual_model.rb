class GatewayVirtualModel < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :steps, default: -> { JSON.parse("[]") }

  validates :slug, presence: true, uniqueness: { scope: :organization_id }

  belongs_to :organization, inverse_of: :gateway_virtual_models
  belongs_to :created_by_user, class_name: "User", foreign_key: "created_by", optional: true,
                               inverse_of: :gateway_virtual_models_created
end
