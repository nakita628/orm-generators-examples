class RecordTrashReceipt < ApplicationRecord
  self.table_name = "record_trash_receipt"
  self.primary_key = %w[table_id action_id record_id deletion_id]

  validates :outcome, presence: true
end
