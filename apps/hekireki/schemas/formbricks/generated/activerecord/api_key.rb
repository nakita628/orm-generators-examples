# Represents enhanced API authentication keys with organization-level ownership.
# Used for authenticating API requests to Formbricks with more granular permissions.
#
# @property id - Unique identifier for the API key
# @property label - Optional descriptive name for the key
# @property hashedKey - Securely stored API key
# @property organization - The organization this key belongs to
# @property creator - User who created this key; null for keys migrated from the legacy table and
# once the creator's account is deleted (the key itself stays: it belongs to the organization)
# @property lastUsedAt - Timestamp of last usage
# @property apiKeyWorkspaces - Workspaces this key has access to
#
# organizationAccess:: [OrganizationAccess]
class ApiKey < ApplicationRecord
  self.table_name = "ApiKey"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  attribute :organizationAccess, default: -> { JSON.parse("{}") }
  alias_attribute :created_at, :createdAt

  validates :label, presence: true
  validates :hashedKey, presence: true
  validates :lookupHash, uniqueness: { allow_nil: true }

  belongs_to :creator, class_name: "User", foreign_key: "createdBy", optional: true, inverse_of: :api_keys_created
  belongs_to :organization, foreign_key: "organizationId", inverse_of: :api_keys
  has_many :api_key_workspaces, foreign_key: "apiKeyId", inverse_of: :api_key, dependent: :destroy
end
