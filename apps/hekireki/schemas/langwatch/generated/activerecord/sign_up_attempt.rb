# One sign-up screening's personal details and verdict (ADR-223), by the screening id the
# SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
# any tenant exists. Owned by the organization module.
#
# email:: Trimmed and lowercased.
# door:: `social`, `passkey`, `email`, `existing` or `company`.
# decision:: `allow`, `refuse` or `unsure`: what the screening decided, refused or not.
# decidedBy:: `let_in`, `hard_rule`, `series`, `score` or `model`.
# userId:: The account the door wrote after this screening; null until it is written.
# announcement:: How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then.
# review:: How staff settled it: `accepted` or `switched_off`; null while open.
# companyName:: The company created or renamed, on the `company` door only (ADR-223 decision 8).
# companySeriesKey:: The company name folded with each run of digits read as `#`: what a series check matches on.
# companyFoldedName:: The company name folded the same way, digits kept: the same name is no look-alike of itself.
# runnerDecision:: `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
#   none, which the runner gate reads; null otherwise (ADR-223).
class SignUpAttempt < ApplicationRecord
  self.table_name = "SignUpAttempt"
  self.primary_key = "screeningId"

  attribute :signalIds, default: -> { [] }
  attribute :underReview, default: false
  alias_attribute :created_at, :createdAt

  validates :email, presence: true
  validates :door, presence: true
  validates :decision, presence: true
  validates :decidedBy, presence: true
end
