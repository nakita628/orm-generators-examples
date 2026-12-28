class RecordTrashMember < ApplicationRecord
  self.table_name = "record_trash_member"
  self.primary_key = %w[operation_id record_id]

  validates :table_id, presence: true

  belongs_to :operation, class_name: "TableTrash", inverse_of: :members
end
