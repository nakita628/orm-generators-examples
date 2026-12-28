# A person outside the space that its members invite to polls. One row per
# address per space: the address book belongs to the space, not to the
# member who added the contact.
#
# source:: How the contact came to exist (`manual`, `import`, `response`); typed by the feature, not a DB enum, so the vocabulary grows without migrations
# created_by_id:: The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them
class Contact < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :email, presence: true, uniqueness: { scope: :space_id }
  validates :name, presence: true
  validates :source, presence: true

  belongs_to :space, inverse_of: :contacts
  belongs_to :created_by, class_name: "User", optional: true, inverse_of: :created_contacts
  has_many :groups, class_name: "ContactGroupMember", inverse_of: :contact, dependent: :destroy
end
