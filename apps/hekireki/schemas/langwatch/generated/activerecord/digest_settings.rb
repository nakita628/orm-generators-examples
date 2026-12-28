# The digest's one settings row. `armed` is unread, kept until a later drop (digest ADR-006).
class DigestSettings < ApplicationRecord
  self.table_name = "DigestSettings"

  attribute :id, default: "singleton"
  attribute :armed, default: false
  alias_attribute :updated_at, :updatedAt
end
