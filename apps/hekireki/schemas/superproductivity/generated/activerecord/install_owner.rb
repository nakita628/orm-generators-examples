# The owner of a server without SMTP: at most one row (the CHECK on
# `singleton` lives in the migration). Set at owner setup or by
# scripts/set-owner.ts; deleting the owner's account empties it.
class InstallOwner < ApplicationRecord
  self.table_name = "install_owner"
  self.primary_key = "singleton"

  attribute :singleton, default: true

  validates :user_id, uniqueness: true

  belongs_to :user
end
