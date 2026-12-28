# Organization-owned business context. A revision is a complete snapshot, never a partial import.
class KnowledgeGraph < ApplicationRecord
  self.table_name = "KnowledgeGraph"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :revision, default: 1
  attribute :document, default: -> { JSON.parse("{\"schemaVersion\":1,\"sections\":[]}") }
  attribute :isDefault, default: false

  validates :id, uniqueness: { scope: :organizationId }
  validates :name, presence: true, uniqueness: { scope: :organizationId }
  validates :creationKey, uniqueness: { scope: :organizationId, allow_nil: true }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :knowledge_graphs
  has_many :revisions, class_name: "KnowledgeGraphRevision", foreign_key: "graphId", inverse_of: :graph,
                       dependent: :destroy
  has_many :workspaces, foreign_key: [ :knowledgeGraphId, :organizationId ], primary_key: [ :id, :organizationId ],
                        inverse_of: :knowledge_graph, dependent: :restrict_with_error
  has_many :datasets, class_name: "FeedbackDirectory", foreign_key: [ :knowledgeGraphId, :organizationId ],
                      primary_key: [ :id, :organizationId ], inverse_of: :knowledge_graph,
                      dependent: :restrict_with_error
end
