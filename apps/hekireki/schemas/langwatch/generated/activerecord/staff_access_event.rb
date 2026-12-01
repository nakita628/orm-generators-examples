# The trail: one row per call a staff session made, written before its handler ran.
#
# functionName:: The ops function called, its input as JSON, and how many rows it answered.
class StaffAccessEvent < ApplicationRecord
  self.table_name = "StaffAccessEvent"

  attribute :permissions, default: -> { [] }

  validates :requestId, presence: true
  validates :method, presence: true
  validates :path, presence: true
  validates :operation, presence: true
end
