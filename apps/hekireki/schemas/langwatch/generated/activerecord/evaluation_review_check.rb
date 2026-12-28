# What one daily check of an online evaluation counted (ADR-283): never a trace id or text.
#
# kind:: thumbs | rejudge
# day:: The UTC day it ran, YYYY-MM-DD
# evaluatorVersion:: The evaluator version it checked; null when the evaluation has none
# note:: Why judging again ended early: budget | errors | no_model | no_results
class EvaluationReviewCheck < ApplicationRecord
  self.table_name = "EvaluationReviewCheck"

  alias_attribute :created_at, :createdAt

  validates :projectId, presence: true
  validates :monitorId, presence: true, uniqueness: { scope: %i[kind day] }
  validates :kind, presence: true
  validates :day, presence: true
  validates :compared, presence: true
  validates :agreed, presence: true
end
