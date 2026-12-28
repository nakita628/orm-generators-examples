use super::booking_source_kind::BookingSourceKind;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// *
/// * One source of a converted booking slice: how many of the slice's units are
/// * planned from, out from and released from one source (a location, the
/// * unplaced units, an unknown origin, no source yet, or the slice's kit).
/// * Kind rules: `locationId` is set if and only if `kind` is LOCATION. Counters
/// * are never negative and `outQuantity + releasedQuantity <= quantity`.
/// * Derived values: pending = `quantity - releasedQuantity - outQuantity`,
/// * history = `dispatchedTotal - outQuantity` = the shares on this row.
/// * Every column is a plain scalar with no Prisma `@relation`, because one more
/// * relation on `BookingAsset` (its grandparent `Booking` is a hub) or a
/// * back-relation on `Location` / `Organization` pushes the extended client's
/// * generics past TypeScript's recursion limit (TS2321). The migration SQL
/// * creates the foreign keys (`bookingAssetId` CASCADE, `locationId` NO ACTION,
/// * `organizationId` CASCADE), the CHECK constraints and the unique key
/// * `BookingAssetSource_slice_kind_location_key` on
/// * `(bookingAssetId, kind, locationId) NULLS NOT DISTINCT`, which Prisma
/// * cannot express. The foreign keys and the unique key are registered in
/// * `src/protected-indexes.ts`. Prisma does not model CHECK constraints and
/// * its schema diffs leave them alone, so they are not registered.
/// *
/// * Deferred constraint triggers, in raw SQL only (migration
/// * `20261112100100_booking_source_contract`), check the source contract at
/// * commit for every writer of `BookingAsset`, `BookingAssetSource`,
/// * `BookingDispositionShare` and `ConsumptionLog` (checks 1 to 10, listed at
/// * the top of that migration): for example a converted slice's rows sum to
/// * its quantity and its dispatches, and every disposition log of a converted
/// * group is fully shared. A write that breaks one fails the whole
/// * transaction. Read that migration before changing how any of those four
/// * tables is written.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BookingAssetSource")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "bookingAssetId", column_type = "Text")]
    pub booking_asset_id: String,
    pub kind: BookingSourceKind,
    #[sea_orm(column_name = "locationId", column_type = "Text")]
    pub location_id: Option<String>,
    pub quantity: i32,
    #[sea_orm(column_name = "outQuantity", default_value = 0)]
    pub out_quantity: i32,
    #[sea_orm(column_name = "releasedQuantity", default_value = 0)]
    pub released_quantity: i32,
    #[sea_orm(column_name = "dispatchedTotal", default_value = 0)]
    pub dispatched_total: i32,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
