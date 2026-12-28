# Sign-up link the owner of a server without SMTP creates; see
# src/private-install/private-install.store.ts. Redeeming deletes the row.
class Invite < ApplicationRecord
  validates :token_hash, presence: true, uniqueness: true
  validates :created_at, presence: true
  validates :expires_at, presence: true

  belongs_to :user, foreign_key: "created_by", inverse_of: :invites
end
