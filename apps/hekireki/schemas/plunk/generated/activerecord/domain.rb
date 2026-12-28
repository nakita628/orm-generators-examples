class Domain < ApplicationRecord
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :verified, default: false
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :domain, presence: true, uniqueness: { scope: :projectId }

  belongs_to :project, foreign_key: "projectId", inverse_of: :domains
  has_many :api_keys, class_name: "ApiKeyDomain", foreign_key: "domainId", inverse_of: :domain, dependent: :destroy
end
