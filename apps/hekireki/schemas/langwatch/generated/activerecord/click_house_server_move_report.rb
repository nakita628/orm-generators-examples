# What each serving process follows of a move, stamped by the database's clock. A process that
# serves (the upgrade ledger's roster) with no report here does not follow moves.
#
# processId:: The process id of the serving roster: `<host>:<pid>:<role>`.
# earlierWrites:: Writes that started under an earlier number and still run.
class ClickHouseServerMoveReport < ApplicationRecord
  self.table_name = "ClickHouseServerMoveReport"
  self.primary_key = %w[organizationId processId]

  validates :number, presence: true
  validates :earlierWrites, presence: true
end
