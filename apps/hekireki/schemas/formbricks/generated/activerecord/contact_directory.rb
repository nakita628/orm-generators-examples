# An organization-level home for contacts, their attribute keys and segments. Workspaces link to one
# directory (or none); several workspaces can share one.
#
# @property name - Required, unique per organization. The 6.3 migration names each directory after its
# workspace.
# @property matchingKey - How a contact is matched: email or userId. Chosen at creation, never changed.
# @property isArchived - An archived directory has no workspaces and keeps its contacts out of view. Only
# an explicit archive sets it; an active directory may have no workspaces (ADR 0064).
# @property workspaces - Workspaces that use this directory. Removing or deleting the last one leaves the
# directory active.
class ContactDirectory < ApplicationRecord
  self.table_name = "ContactDirectory"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :isArchived, default: false

  enum :matchingKey, { email: "email", user_id: "userId" }, validate: true

  validates :name, presence: true, uniqueness: { scope: :organizationId }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :contact_directories
  has_many :workspaces, foreign_key: "contactDirectoryId", inverse_of: :contact_directory, dependent: :nullify
  has_many :contacts, foreign_key: "directoryId", inverse_of: :directory, dependent: :destroy
  has_many :attribute_keys, class_name: "ContactAttributeKey", foreign_key: "directoryId", inverse_of: :directory,
                            dependent: :destroy
  has_many :segments, foreign_key: "directoryId", inverse_of: :directory, dependent: :destroy
end
