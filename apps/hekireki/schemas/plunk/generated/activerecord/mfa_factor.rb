# A second factor a user signs in with. Kept off the User row because UserService caches whole
# users in Redis, and secrets must not be copied there. One row per factor: at most one
# authenticator app, and any number of passkeys.
class MfaFactor < ApplicationRecord
  self.inheritance_column = nil
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :transports, default: -> { [] }
  alias_attribute :created_at, :createdAt

  enum :type, { totp: "TOTP", passkey: "PASSKEY" }, validate: true

  validates :credentialId, uniqueness: { allow_nil: true }

  belongs_to :user, foreign_key: "userId", inverse_of: :mfa_factors
end
