# A Member attribute key (ENG-7468): one entry of an organization-wide list that Owners and Managers
# define, such as Country. Dashboard Viewer access matches a Feedback Record field against a viewer's
# values for a key. The built-in Email attribute is never stored: it is read from the login email.
#
# @property key - The identifier used in Dashboard Viewer access and CSV columns. Never changes.
# @property label - The name shown as a column and field label
class MemberAttributeKey < ApplicationRecord
  self.table_name = "MemberAttributeKey"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }

  validates :key, presence: true, uniqueness: { scope: :organizationId }
  validates :label, presence: true

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :member_attribute_keys
  has_many :values, class_name: "MemberAttributeValue", foreign_key: "attributeKeyId", inverse_of: :attribute_key,
                    dependent: :destroy
  has_many :invite_values, class_name: "InviteAttributeValue", foreign_key: "attributeKeyId", inverse_of: :attribute_key,
                           dependent: :destroy
  has_many :dashboard_viewer_access, class_name: "FeedbackDirectoryViewerCondition", foreign_key: "attributeKeyId",
                                     inverse_of: :attribute_key, dependent: :restrict_with_error
end
