# An organization's move between ClickHouse servers, owned by process-stores: one row per
# organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
# Spec: specs/private-dataplane/clickhouse-live-switch.feature.
#
# label:: The label of the staged route the organization moves to or back from.
# number:: Grows with every change, so a process reports exactly the state it follows.
# phase:: open | held
# heldSince:: When the hold began, and when any reader opens it again unless its driver renews it.
# writeDatabase:: The database of aliases its writes go through; null while no move is prepared.
# writeRole:: On a managed server, which has no alias tables: the role its writes name instead.
# returnRole:: The role its writes name once a hold ran out, while the user's default role is closed.
# direction:: out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched.
# note:: Why the state last changed, for the operator who reads it.
# copiedSince:: Every row written before this is on the other server; null until a full copy ended.
class ClickHouseServerMove < ApplicationRecord
  self.table_name = "ClickHouseServerMove"
  self.primary_key = "organizationId"

  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :label, presence: true
  validates :number, presence: true
  validates :phase, presence: true
end
