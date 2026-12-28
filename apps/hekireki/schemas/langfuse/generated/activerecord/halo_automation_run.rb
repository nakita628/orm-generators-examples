class HaloAutomationRun < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :occurrence_key, uniqueness: { scope: :automation_id, allow_nil: true }
  validates :instruction, presence: true
  validates :status, presence: true
  validates :agent_run_id,
            uniqueness: { scope: :agent_run_project_id, conditions: -> { where.not(agent_run_project_id: nil) }, allow_nil: true }

  belongs_to :automation, class_name: "HaloAutomation", inverse_of: :runs
  belongs_to :manually_triggered_by_user, class_name: "User", optional: true,
                                          inverse_of: :manually_triggered_halo_automation_runs
  belongs_to :agent_run, class_name: "InAppAgentRun", foreign_key: %i[agent_run_id agent_run_project_id], optional: true,
                         inverse_of: :halo_automation_run
end
