class RecordTrashAction < ApplicationRecord
  self.table_name = "record_trash_action"
  self.primary_key = %w[table_id id]

  validates :kind, presence: true
  validates :actor_id, presence: true
  validates :state, presence: true
end
