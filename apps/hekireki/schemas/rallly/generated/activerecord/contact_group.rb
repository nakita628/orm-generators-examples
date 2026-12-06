class ContactGroup < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :name, presence: true, uniqueness: { scope: :space_id }

  belongs_to :space, inverse_of: :contact_groups
  has_many :members, class_name: "ContactGroupMember", foreign_key: "group_id", inverse_of: :group, dependent: :destroy
end
