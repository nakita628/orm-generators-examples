# Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
# spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
# sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
#
# screeningId:: The screening that decided it: at sign-up, or at the account's first gated door.
# decision:: That screening's verdict: allow, unsure or refuse.
# settledAt:: When an operator or an agent accepted it; null while it waits or when it never waited.
class SignUpReview < ApplicationRecord
  self.table_name = "SignUpReview"
  self.primary_key = "userId"

  alias_attribute :created_at, :createdAt

  validates :screeningId, presence: true
  validates :decision, presence: true
  validates :underReview, inclusion: { in: [ true, false ] }
end
