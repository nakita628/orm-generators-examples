class Report < ApplicationRecord
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  enum :visibility, { private: "PRIVATE", project: "PROJECT" }, default: :private, prefix: true, validate: true

  validates :title, presence: true

  belongs_to :project, inverse_of: :reports
  belongs_to :owner, class_name: "User", optional: true, inverse_of: :reports
  has_many :versions, class_name: "ReportVersion", inverse_of: :report, dependent: :destroy
end
