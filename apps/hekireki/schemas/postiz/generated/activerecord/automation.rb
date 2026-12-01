class Automation < ApplicationRecord
  self.table_name = "Automation"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { SecureRandom.uuid }
  attribute :channels, default: -> { [] }
  attribute :activated, default: true
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :name, presence: true
  validates :platform, presence: true
  validates :data, presence: true

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :automations
  has_many :runs, class_name: "AutomationRun", foreign_key: "automationId", inverse_of: :automation,
                  dependent: :restrict_with_error
end
