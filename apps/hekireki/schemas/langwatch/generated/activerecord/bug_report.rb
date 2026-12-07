# screeningVerdict:: Intake screening: "ok" or "suspicious"; null on reports filed before screening.
# callerBucket:: A hash of the caller's rate-limit bucket, never the address.
# titleFingerprint:: A hash of the title's shape (case, digits, punctuation and spacing collapsed).
class BugReport < ApplicationRecord
  self.table_name = "BugReport"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  attribute :sessionTruncated, default: false
  attribute :screeningReasons, default: -> { [] }
  alias_attribute :created_at, :createdAt

  validates :source, presence: true
  validates :kind, presence: true
  validates :title, presence: true
end
