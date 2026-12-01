# The organization copy ledger (staff-access module ADR-002): which source object a copy made
# which target object from, so a rerun into the same organization adds only what is new.
#
# targetId:: Null while the source is reserved and its target is not made yet.
# incomplete:: Why the made target is short of its source, e.g. a prompt missing later versions.
class StaffAccessCopyLedger < ApplicationRecord
  self.table_name = "StaffAccessCopyLedger"

  alias_attribute :created_at, :createdAt

  validates :requestId, presence: true
  validates :sourceOrganizationId, presence: true
  validates :targetOrganizationId, presence: true, uniqueness: { scope: [ :kind, :sourceId ] }
  validates :kind, presence: true
  validates :sourceId, presence: true
  validates :sourceProjectId, presence: true
end
