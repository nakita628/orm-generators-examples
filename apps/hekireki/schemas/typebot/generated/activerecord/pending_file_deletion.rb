class PendingFileDeletion < ApplicationRecord
  self.table_name = "PendingFileDeletion"

  attribute :id, default: -> { Cuid.generate }
  attribute :recheck, default: false

  validates :workspaceId, presence: true
  validates :typebotId, presence: true
  validates :resultIds, exclusion: { in: [ nil ] }
  validates :deleteBot, inclusion: { in: [ true, false ] }
  validates :stores, exclusion: { in: [ nil ] }
end
