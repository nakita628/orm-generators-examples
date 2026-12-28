# A private endpoint staff registered for one organization (ADR-203): the exact addresses of a
# PrivateLink endpoint's interfaces and the one port it serves. Owned by model-provider.
class PrivateModelEndpoint < ApplicationRecord
  self.table_name = "PrivateModelEndpoint"

  attribute :addresses, default: -> { [] }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true
  validates :name, presence: true
  validates :region, presence: true
  validates :port, presence: true
end
