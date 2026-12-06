# Defines a segment of contacts based on attributes.
# Used for targeting surveys to specific user groups.
#
# @property id - Unique identifier for the segment
# @property title - Display name of the segment
# @property filters - Rules defining the segment
# @property isPrivate - Whether the segment is private
# @property directory - The contact directory this segment belongs to
# @property workspace - The workspace the segment was created in; never used for lookup or access
#
# filters:: [SegmentFilter]
class Segment < ApplicationRecord
  self.table_name = "Segment"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :isPrivate, default: true
  attribute :filters, default: -> { JSON.parse("[]") }

  validates :title, presence: true, uniqueness: { scope: :workspaceId, conditions: -> { where.not(workspaceId: nil) } }
  validates :title, uniqueness: { scope: :directoryId, conditions: -> { where.not(directoryId: nil) } }

  belongs_to :workspace, foreign_key: "workspaceId", optional: true, inverse_of: :segments
  belongs_to :directory, class_name: "ContactDirectory", foreign_key: "directoryId", optional: true,
                         inverse_of: :segments
  has_many :surveys, foreign_key: "segmentId", inverse_of: :segment, dependent: :nullify
end
