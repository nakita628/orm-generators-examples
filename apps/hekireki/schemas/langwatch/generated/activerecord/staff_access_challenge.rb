# A single-use WebAuthn challenge staff access issued to one person, for one purpose.
class StaffAccessChallenge < ApplicationRecord
  self.table_name = "StaffAccessChallenge"

  alias_attribute :created_at, :createdAt

  validates :userId, presence: true
  validates :purpose, presence: true
  validates :challenge, presence: true
  validates :expiresAt, presence: true
end
