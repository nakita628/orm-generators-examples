# The online evaluations a member lets a stronger model judge again; no row means off (ADR-283).
class EvaluationAuditSwitch < ApplicationRecord
  self.table_name = "EvaluationAuditSwitch"
  self.primary_key = "monitorId"

  validates :projectId, presence: true
  validates :enabledById, presence: true
  validates :enabledAt, presence: true
end
