class LiteLLMRoleAssignment < ApplicationRecord
  self.table_name = "LiteLLM_RoleAssignment"
  self.primary_key = %w[user_id role_id]

  validates :assigned_by, presence: true

  belongs_to :user, class_name: "LiteLLMUserTable"
end
