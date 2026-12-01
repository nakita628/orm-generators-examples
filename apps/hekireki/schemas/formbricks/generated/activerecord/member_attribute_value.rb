# One value of one Member attribute for one membership. A member holds several values for a key as
# several rows ("Sweden", "Norway"). Deleted with the membership or the key.
#
# @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
# @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
# "Sweden" is one value
class MemberAttributeValue < ApplicationRecord
  self.table_name = "MemberAttributeValue"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :value, presence: true
  validates :normalizedValue, presence: true, uniqueness: { scope: [ :attributeKeyId, :userId ] }

  belongs_to :attribute_key, class_name: "MemberAttributeKey", foreign_key: "attributeKeyId", inverse_of: :values
  belongs_to :membership, foreign_key: [ :userId, :organizationId ], inverse_of: :attribute_values
end
