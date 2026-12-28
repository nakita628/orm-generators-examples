class HaloAutomationTrigger < ApplicationRecord
  self.inheritance_column = nil

  attribute :id, default: -> { Cuid.generate }

  enum :type, { schedule: "SCHEDULE" }, validate: true

  validates :position, presence: true, uniqueness: { scope: %i[automation_id type] }
  validates :cron, presence: true
  validates :time_zone, presence: true

  belongs_to :automation, class_name: "HaloAutomation", inverse_of: :triggers
end
