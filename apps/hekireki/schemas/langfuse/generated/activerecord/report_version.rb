class ReportVersion < ApplicationRecord
  self.primary_key = %w[report_id version]

  attribute :layout, default: -> { JSON.parse("{\"kind\":\"default\"}") }

  belongs_to :report, inverse_of: :versions
  has_many :documents, class_name: "ReportVersionDocument", foreign_key: %i[report_id report_version],
                       inverse_of: :report_version, dependent: :destroy
end
