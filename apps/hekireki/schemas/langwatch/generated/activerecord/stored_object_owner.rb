class StoredObjectOwner < ApplicationRecord
  self.table_name = "StoredObjectOwner"
  self.primary_key = %w[tenantId objectId ownerKind ownerId]

  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt
end
