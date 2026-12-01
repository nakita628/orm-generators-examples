# One row per change to a skew protection threshold (the environment's, or one task's): set,
# moved or cleared. Written in the same transaction as the change. Read by the Deployments
# History popover.
#
# taskIdentifier:: The task whose threshold changed. Null for the environment's threshold.
# kind:: "set" | "cleared" | "cleared-by-rollback"
# version:: The threshold version the row is about (for a clear, the version that was cleared).
# currentVersion:: The current deployment's version when the change was made.
# source:: "dashboard" | "api" | "rollback" | "migrated"
class SkewProtectionThresholdChange < ApplicationRecord
  self.table_name = "SkewProtectionThresholdChange"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt

  validates :kind, presence: true
  validates :version, presence: true
  validates :source, presence: true

  belongs_to :environment, class_name: "RuntimeEnvironment", foreign_key: "environmentId",
                           inverse_of: :skew_protection_threshold_changes
end
