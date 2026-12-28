# Represents a feedback directory (Hub tenant) owned by an organization.
# Directories group feedback data and are assigned to workspaces for access control.
#
# @property id - Unique identifier for the directory
# @property name - Display name of the directory
# @property isArchived - Soft delete flag
# @property organization - The parent organization
# @property workspaces - Workspaces assigned to this directory
#
# knowledgeGraphId:: Retained when the dataset loses its last workspace; defaults only on creation.
# viewerAccessJoin:: How the Dashboard Viewer access conditions combine: every one ("all") or at least one ("any").
# viewer_access_conditions:: Dashboard Viewer access (ENG-7476, ADR-0061): with no conditions, Dashboard Viewers see every record.
class FeedbackDirectory < ApplicationRecord
  self.table_name = "FeedbackDirectory"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :isArchived, default: false

  enum :viewerAccessJoin, { all: "all", any: "any" }, default: :all, prefix: true, validate: true

  validates :name, presence: true, uniqueness: { scope: :organizationId }

  belongs_to :knowledge_graph, foreign_key: [ :knowledgeGraphId, :organizationId ],
                               primary_key: [ :id, :organizationId ], inverse_of: :datasets
  belongs_to :organization, foreign_key: "organizationId", inverse_of: :feedback_directories
  has_one :taxonomy_context_delivery, foreign_key: "feedbackDirectoryId", inverse_of: :feedback_directory,
                                      dependent: :destroy
  has_many :workspaces, class_name: "FeedbackDirectoryWorkspace", foreign_key: "feedbackDirectoryId",
                        inverse_of: :feedback_directory, dependent: :destroy
  has_many :feedback_sources, foreign_key: "feedbackDirectoryId", inverse_of: :feedback_directory, dependent: :destroy
  has_many :charts, foreign_key: "feedbackDirectoryId", inverse_of: :feedback_directory, dependent: :restrict_with_error
  has_many :viewer_access_conditions, class_name: "FeedbackDirectoryViewerCondition", foreign_key: "feedbackDirectoryId",
                                      inverse_of: :feedback_directory, dependent: :destroy
end
