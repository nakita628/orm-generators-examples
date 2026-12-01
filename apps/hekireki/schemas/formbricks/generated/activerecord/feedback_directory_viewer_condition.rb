# One condition of a Feedback Dataset's Dashboard Viewer access: the record field `field` equals one of
# the viewer's values for the Member attribute (ADR-0061). `field` names a string field of the Feedback
# Record itself or an embedded-data key. A key in use cannot be deleted (`onDelete: Restrict`).
#
# @property field - A Feedback Record string field id, or `ed:<key>` for an embedded-data key
# @property attributeKey - The Member attribute matched against; null means the built-in Email
class FeedbackDirectoryViewerCondition < ApplicationRecord
  self.table_name = "FeedbackDirectoryViewerCondition"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :order, default: 0

  validates :field, presence: true

  belongs_to :feedback_directory, foreign_key: "feedbackDirectoryId", inverse_of: :viewer_access_conditions
  belongs_to :attribute_key, class_name: "MemberAttributeKey", foreign_key: "attributeKeyId", optional: true,
                             inverse_of: :dashboard_viewer_access
end
