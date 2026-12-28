class HaloAutomation < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :name, presence: true
  validates :instruction, presence: true
  validates :schedule_cursor, presence: true

  belongs_to :project, inverse_of: :halo_automations
  belongs_to :creator, class_name: "User", foreign_key: "created_by_user_id", optional: true,
                       inverse_of: :halo_automations
  has_many :triggers, class_name: "HaloAutomationTrigger", foreign_key: "automation_id", inverse_of: :automation,
                      dependent: :destroy
  has_many :runs, class_name: "HaloAutomationRun", foreign_key: "automation_id", inverse_of: :automation,
                  dependent: :destroy
end
