# Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
# TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
# and lets a submitted code be found with one indexed lookup.
class MfaRecoveryCode < ApplicationRecord
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  alias_attribute :created_at, :createdAt

  validates :codeHash, presence: true, uniqueness: true

  belongs_to :user, foreign_key: "userId", inverse_of: :mfa_recovery_codes
end
