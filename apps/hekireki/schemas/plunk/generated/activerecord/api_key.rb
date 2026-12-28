# A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
# never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
#
# fullAccess:: fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
#   resource -> "read" | "write"; a missing resource means no access.
# domainRestricted:: A separate flag so deleting the last allowed domain blocks the key instead of opening it up
# replacedById:: Set on the old key when it is rolled
class ApiKey < ApplicationRecord
  self.implicit_order_column = "createdAt"

  def self.instance_method_already_implemented?(method_name)
    dangerous_attribute_method?(method_name) || super
  end
  private_class_method :instance_method_already_implemented?

  def read_attribute_for_serialization(name)
    if has_attribute?(name) && self.class.dangerous_attribute_method?(name)
      _read_attribute(name.to_s)
    else
      super
    end
  end

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :fullAccess, default: true
  attribute :permissions, default: -> { JSON.parse("{}") }
  attribute :domainRestricted, default: false
  alias_attribute :hash_value, :hash
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :format, { legacy: "LEGACY", v1: "V1" }, validate: true

  validates :name, presence: true
  validates :hash_value, presence: true, uniqueness: true
  validates :lastFour, presence: true
  validates :replacedById, uniqueness: { allow_nil: true }

  belongs_to :project, foreign_key: "projectId", inverse_of: :api_keys
  belongs_to :created_by, class_name: "User", foreign_key: "createdById", optional: true, inverse_of: :api_keys_created
  belongs_to :revoked_by, class_name: "User", foreign_key: "revokedById", optional: true, inverse_of: :api_keys_revoked
  belongs_to :replaced_by, class_name: "ApiKey", foreign_key: "replacedById", optional: true, inverse_of: :replaces
  has_one :replaces, class_name: "ApiKey", foreign_key: "replacedById", inverse_of: :replaced_by, dependent: :nullify
  has_many :domains, class_name: "ApiKeyDomain", foreign_key: "apiKeyId", inverse_of: :api_key, dependent: :destroy
end
