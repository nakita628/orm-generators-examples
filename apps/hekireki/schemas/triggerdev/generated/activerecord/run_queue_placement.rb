# Run-queue partition of each environment placed away from today's node (partition 0).
# No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
# A row is created by a unique insert and changed only by
# compare-and-set on `epoch`.
# No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
# environment is placed before its API key can reach any process. A row turns STABLE
# only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
# rows left in PLACING, including ones whose environment was never created.
class RunQueuePlacement < ApplicationRecord
  self.table_name = "RunQueuePlacement"
  self.primary_key = "environmentId"

  attribute :epoch, default: 1
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :state, { placing: "PLACING", stable: "STABLE", moving: "MOVING", retired: "RETIRED" }, validate: true
  enum :reason, { env_pin: "ENV_PIN", org_pin: "ORG_PIN", rebalance: "REBALANCE", default_rule: "DEFAULT_RULE" },
       validate: true

  validates :organizationId, presence: true
  validates :partition, presence: true
end
