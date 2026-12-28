defmodule Shelf.BookingDispositionShare do
  @moduledoc """
  *
  * Quantity-level attribution of a disposition log in a converted
  * (booking, asset) group: `quantity` units of `consumptionLogId` count against
  * slice `bookingAssetId` and its source row `bookingAssetSourceId`.
  * Every disposition log of a converted group is fully shared (the shares sum
  * to the log's quantity). `bookingAssetId` NULL is an orphaned share: its
  * slice was removed, or at conversion the quantity fitted no slice. It counts
  * against nobody and is never redistributed. Several rows may carry the same
  * (log, slice, source) tuple, so there is deliberately no uniqueness on it.
  * Plain scalar columns with no Prisma `@relation`, for the same TS2321 reason
  * as `BookingAssetSource`. The migration SQL creates the foreign keys
  * (`consumptionLogId`, `bookingId`, `assetId`, `organizationId` CASCADE;
  * `bookingAssetId`, `bookingAssetSourceId` SET NULL) and the `quantity > 0`
  * CHECK; the foreign keys are registered in `src/protected-indexes.ts`.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Shelf.PrismaDateTime, autogenerate: {Shelf.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          consumption_log_id: String.t(),
          booking_id: String.t(),
          asset_id: String.t(),
          booking_asset_id: String.t() | nil,
          booking_asset_source_id: String.t() | nil,
          quantity: integer(),
          origin: atom(),
          inserted_at: DateTime.t()
        }

  schema "BookingDispositionShare" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:consumption_log_id, :string, source: :consumptionLogId)
    field(:booking_id, :string, source: :bookingId)
    field(:asset_id, :string, source: :assetId)
    field(:booking_asset_id, :string, source: :bookingAssetId)
    field(:booking_asset_source_id, :string, source: :bookingAssetSourceId)
    field(:quantity, :integer)
    field(:origin, Ecto.Enum, values: [:SEEDED, :RECORDED, :OVERFLOW])
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end