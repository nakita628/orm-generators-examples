# An operator's enrolled coding agent (ADR-202, staff-access module). Its key `lwsr_<lookupId>_<secret>`
# can only create, poll, redeem and end its own staff access requests; the secret is stored as its SHA-256 hash.
class StaffAccessRequester < ApplicationRecord
  self.table_name = "StaffAccessRequester"

  alias_attribute :created_at, :createdAt

  validates :ownerUserId, presence: true
  validates :name, presence: true
  validates :lookupId, presence: true, uniqueness: true
  validates :hashedSecret, presence: true
  validates :expiresAt, presence: true
end
