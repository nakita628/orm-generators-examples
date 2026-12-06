# A second factor a user signs in with. Kept off the User row because UserService caches whole
# users in Redis, and secrets must not be copied there. One row per factor, so passkeys can be
# added later as another type with their own columns.
class MfaFactor < ApplicationRecord
  self.inheritance_column = nil
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  alias_attribute :created_at, :createdAt

  enum :type, { totp: "TOTP" }, validate: true

  belongs_to :user, foreign_key: "userId", inverse_of: :mfa_factors
end
