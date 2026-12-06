class EncryptionKey < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :status, { active: "ACTIVE", decrypt_only: "DECRYPT_ONLY" }, default: :active, validate: true

  validates :version, presence: true, uniqueness: true
  validates :wrapped_key, exclusion: { in: [ nil ] }
  validates :provider, presence: true
  validates :kek_ref, presence: true
end
