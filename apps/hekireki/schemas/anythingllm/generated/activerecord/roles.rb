class Roles < ApplicationRecord
  attribute :permissions, default: "[]"
  attribute :createdAt, PrismaDateTime.new, default: -> { Time.current }
  attribute :lastUpdatedAt, PrismaDateTime.new, default: -> { Time.current }
  alias_attribute :created_at, :createdAt

  validates :name, presence: true, uniqueness: true
  validates :label, presence: true
end
