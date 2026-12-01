class AutomationRun < ApplicationRecord
  self.table_name = "AutomationRun"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :status, { queued: "QUEUED", sent: "SENT", skipped: "SKIPPED", failed: "FAILED" }, default: :queued,
                                                                                          validate: true

  validates :integrationId, presence: true, uniqueness: { scope: :eventId }
  validates :platform, presence: true
  validates :accountId, presence: true
  validates :releaseId, presence: true, uniqueness: { scope: [ :automationId, :senderId ] }
  validates :eventId, presence: true
  validates :senderId, presence: true
  validates :text, presence: true

  belongs_to :automation, foreign_key: "automationId", inverse_of: :runs
  belongs_to :organization, foreign_key: "organizationId", inverse_of: :automation_runs
end
