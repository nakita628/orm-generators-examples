# Main grouping mechanism for resources in Formbricks.
# Each organization can have multiple workspaces to separate different applications or products.
#
# @property id - Unique identifier for the workspace
# @property name - Display name of the workspace
# @property organization - Reference to parent organization
# @property surveys - Collection of surveys in this workspace
# @property styling - Workspace-wide styling configuration
# @property config - Workspace-specific configuration
# @property recontactDays - Default recontact delay for surveys
# @property placement - Default widget placement for in-app surveys
#
# knowledgeGraphId:: The insert trigger supplies the organization's default for old and new writers.
# config:: [WorkspaceConfig]
# overlayColor:: Custom overlay colour (hex, no alpha) and opacity (10-100%). null = the preset for `overlay`.
# default_brand_kit:: The Workspace default kit (GLOSSARY): new surveys start with it. Required. An insert that leaves it out
#   gets the Organization default kit, or a fresh kit named after the workspace, from the
#   `brand_kit_workspace_default` trigger, so the default is DB-generated here.
class Workspace < ApplicationRecord
  self.table_name = "Workspace"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :config, default: -> { JSON.parse("{}") }
  attribute :recontactDays, default: 7
  attribute :clickOutsideClose, default: true
  attribute :appSetupCompleted, default: false

  enum :placement, { bottom_left: "bottomLeft", bottom_right: "bottomRight", top_left: "topLeft", top_right: "topRight", center: "center" },
       default: :bottom_right, validate: true
  enum :overlay, { none: "none", light: "light", dark: "dark" }, default: :none, prefix: true, validate: true

  validates :name, presence: true, uniqueness: { scope: :organizationId }
  validates :legacyEnvironmentId, uniqueness: { allow_nil: true }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :workspaces
  belongs_to :knowledge_graph, foreign_key: [ :knowledgeGraphId, :organizationId ],
                               primary_key: [ :id, :organizationId ], inverse_of: :workspaces
  belongs_to :contact_directory, foreign_key: "contactDirectoryId", optional: true, inverse_of: :workspaces
  belongs_to :default_brand_kit, class_name: "BrandKit", foreign_key: "defaultBrandKitId",
                                 inverse_of: :default_for_workspaces
  has_many :languages, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :embedded_data, class_name: "EmbeddedData", foreign_key: "workspaceId", inverse_of: :workspace,
                           dependent: :destroy
  has_many :workspace_teams, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :feedback_directory_workspaces, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :charts, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :dashboards, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :embedded_field_labels, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :creatives, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :distributions, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :attachment_exports, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :brand_kits, class_name: "BrandKitWorkspace", foreign_key: "workspaceId", inverse_of: :workspace,
                        dependent: :destroy
  has_many :surveys, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :contacts, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :nullify
  has_many :action_classes, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :contact_attribute_keys, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :nullify
  has_many :webhooks, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :tags, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :segments, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :nullify
  has_many :integrations, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :api_key_workspaces, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :feedback_sources, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :workflows, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :survey_invites, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :workflow_runs, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :workflow_schedules, foreign_key: "workspaceId", inverse_of: :workspace, dependent: :destroy
  has_many :mcp_grants, class_name: "McpGrantWorkspace", foreign_key: "workspaceId", inverse_of: :workspace,
                        dependent: :destroy
end
