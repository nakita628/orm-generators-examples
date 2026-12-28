# Immutable context versions, including the initial empty graph. Written in the graph transaction.
class KnowledgeGraphRevision < ApplicationRecord
  self.table_name = "KnowledgeGraphRevision"
  self.primary_key = %w[graphId revision]

  validates :document, exclusion: { in: [ nil ] }

  belongs_to :graph, class_name: "KnowledgeGraph", foreign_key: "graphId", inverse_of: :revisions
end
