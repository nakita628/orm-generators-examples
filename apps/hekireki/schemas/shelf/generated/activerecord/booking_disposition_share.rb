# *
# * Quantity-level attribution of a disposition log in a converted
# * (booking, asset) group: `quantity` units of `consumptionLogId` count against
# * slice `bookingAssetId` and its source row `bookingAssetSourceId`.
# * Every disposition log of a converted group is fully shared (the shares sum
# * to the log's quantity). `bookingAssetId` NULL is an orphaned share: its
# * slice was removed, or at conversion the quantity fitted no slice. It counts
# * against nobody and is never redistributed. Several rows may carry the same
# * (log, slice, source) tuple, so there is deliberately no uniqueness on it.
# * Plain scalar columns with no Prisma `@relation`, for the same TS2321 reason
# * as `BookingAssetSource`. The migration SQL creates the foreign keys
# * (`consumptionLogId`, `bookingId`, `assetId`, `organizationId` CASCADE;
# * `bookingAssetId`, `bookingAssetSourceId` SET NULL) and the `quantity > 0`
# * CHECK; the foreign keys are registered in `src/protected-indexes.ts`.
class BookingDispositionShare < ApplicationRecord
  self.table_name = "BookingDispositionShare"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt

  enum :origin, { seeded: "SEEDED", recorded: "RECORDED", overflow: "OVERFLOW" }, validate: true

  validates :organizationId, presence: true
  validates :consumptionLogId, presence: true
  validates :bookingId, presence: true
  validates :assetId, presence: true
  validates :quantity, presence: true
end
