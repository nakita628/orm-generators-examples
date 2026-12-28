# A hostname an organization bound to one of its own private endpoints (ADR-203). The endpoint
# is a plain column: the owning service removes the bindings with the endpoint.
class PrivateModelEndpointBinding < ApplicationRecord
  self.table_name = "PrivateModelEndpointBinding"

  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true, uniqueness: { scope: :hostname }
  validates :endpointId, presence: true
  validates :hostname, presence: true
end
