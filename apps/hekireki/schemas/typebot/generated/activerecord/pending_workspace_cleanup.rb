class PendingWorkspaceCleanup < ApplicationRecord
  self.table_name = "PendingWorkspaceCleanup"
  self.primary_key = "workspaceId"

  validates :claimableCustomPlanId, uniqueness: { allow_nil: true }
  validates :checkoutExpiresAt, presence: true
  validates :stripeIds, exclusion: { in: [ nil ] }
  validates :hasFilesToDelete, inclusion: { in: [ true, false ] }
end
