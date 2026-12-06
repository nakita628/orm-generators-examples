# One staff access request and, once redeemed, the one-hour session it became.
#
# functions:: The ops functions the approval named; the passkey signed this list.
# counterpartOrganizationId:: A copy side's other organization, signed with the approval (staff-access module ADR-002).
# copyGrant:: What a copy target may create, fixed when asked; shown, signed and enforced as stored.
# subjectUserIds:: The people an `account:suspend` request names; the passkey signs them (ADR-209).
# bannedDomains:: The domains a `signup:ban-domain` request names; the passkey signs them (ADR-218).
# plusAddressDomains:: The domains a `signup:allow-plus-domain` request names; the passkey signs them (ADR-221).
# plusAddressChange:: `allow` or `remove`, only on a `signup:allow-plus-domain` request; signed (ADR-221).
# leaseMinutes:: How long an `ops:lease` lasts from its redeem; the passkey signs it (ADR-219).
# featureFlagKey:: The flag a `platform:feature-flag-rule` request sets, the value, and the organizations it
#   names; the passkey signs all three (ADR-222).
class StaffAccessRequest < ApplicationRecord
  self.table_name = "StaffAccessRequest"

  attribute :scopes, default: -> { [] }
  attribute :functions, default: -> { [] }
  attribute :copyGrant, default: -> { [] }
  attribute :subjectUserIds, default: -> { [] }
  attribute :bannedDomains, default: -> { [] }
  attribute :plusAddressDomains, default: -> { [] }
  attribute :featureFlagOrganizationIds, default: -> { [] }
  attribute :spendApproved, default: false
  alias_attribute :created_at, :createdAt

  validates :requesterId, presence: true
  validates :ownerUserId, presence: true
  validates :reason, presence: true
  validates :codeChallenge, presence: true
  validates :machine, presence: true
  validates :status, presence: true
  validates :expiresAt, presence: true
  validates :apiKeyId, uniqueness: { allow_nil: true }
  validates :opsTokenLookupId, uniqueness: { allow_nil: true }
end
