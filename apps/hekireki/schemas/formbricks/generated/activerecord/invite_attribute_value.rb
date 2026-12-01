# Member attribute values an invite carries. Copied onto the membership when the person accepts.
class InviteAttributeValue < ApplicationRecord
  self.table_name = "InviteAttributeValue"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :value, presence: true
  validates :normalizedValue, presence: true, uniqueness: { scope: [ :inviteId, :attributeKeyId ] }

  belongs_to :invite, foreign_key: "inviteId", inverse_of: :attribute_values
  belongs_to :attribute_key, class_name: "MemberAttributeKey", foreign_key: "attributeKeyId", inverse_of: :invite_values
end
