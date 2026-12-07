# Records of previously-valid API keys that are still accepted for authentication
# during a grace window after rotation. Extend or end the grace period by updating `expiresAt`.
#
# quarantinedAt:: Set when the rotated key is known to be compromised. Until `expiresAt` it can only
#   trigger tasks, instead of keeping full access for the grace period.
# lastUsedAt:: When a quarantined key was last used, so its owner can tell whether anything still uses it.
#   Written at most once a minute, and only while the key is quarantined.
class RevokedApiKey < ApplicationRecord
  self.table_name = "RevokedApiKey"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt

  validates :apiKey, presence: true
  validates :expiresAt, presence: true

  belongs_to :runtime_environment, foreign_key: "runtimeEnvironmentId", inverse_of: :revoked_api_keys
end
