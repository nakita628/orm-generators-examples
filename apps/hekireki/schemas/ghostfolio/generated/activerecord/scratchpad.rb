class Scratchpad < ApplicationRecord
  self.table_name = "Scratchpad"
  self.primary_key = "userId"

  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :content, presence: true

  belongs_to :user, foreign_key: "userId", inverse_of: :scratchpad
end
