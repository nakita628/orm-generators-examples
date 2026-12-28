# An admin asked for overseer access to the organization's personal projects (modules/organization/
# specs/overseer-access-request.feature). One row per organization; it never turns access on.
#
# staffNotifiedAt:: When LangWatch staff were told; null while they were not.
class OverseerAccessRequest < ApplicationRecord
  self.table_name = "OverseerAccessRequest"
  self.primary_key = "organizationId"

  validates :requestedByUserId, presence: true
  validates :requestedAt, presence: true
end
