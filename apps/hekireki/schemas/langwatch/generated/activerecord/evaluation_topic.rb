# A topic an online evaluation's topic clustering found (ADR-262): its name, and the centroid and
# p95 distance later windows assign by. Kept apart from `Topic`, which the daily clustering owns.
class EvaluationTopic < ApplicationRecord
  self.table_name = "EvaluationTopic"

  alias_attribute :created_at, :createdAt

  validates :projectId, presence: true
  validates :monitorId, presence: true
  validates :name, presence: true
  validates :centroid, exclusion: { in: [ nil ] }
  validates :p95Distance, presence: true
  validates :embeddingsModel, presence: true
end
