class ContactGroupMember < ApplicationRecord
  self.primary_key = %w[group_id contact_id]

  belongs_to :group, class_name: "ContactGroup", inverse_of: :members
  belongs_to :contact, inverse_of: :groups
end
