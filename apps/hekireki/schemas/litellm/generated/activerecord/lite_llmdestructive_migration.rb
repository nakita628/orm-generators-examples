class LiteLLMDestructiveMigration < ApplicationRecord
  self.table_name = "LiteLLM_DestructiveMigration"
  self.primary_key = "migration_name"
end
