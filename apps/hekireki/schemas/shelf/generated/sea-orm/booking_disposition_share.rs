use super::disposition_share_origin::DispositionShareOrigin;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// *
/// * Quantity-level attribution of a disposition log in a converted
/// * (booking, asset) group: `quantity` units of `consumptionLogId` count against
/// * slice `bookingAssetId` and its source row `bookingAssetSourceId`.
/// * Every disposition log of a converted group is fully shared (the shares sum
/// * to the log's quantity). `bookingAssetId` NULL is an orphaned share: its
/// * slice was removed, or at conversion the quantity fitted no slice. It counts
/// * against nobody and is never redistributed. Several rows may carry the same
/// * (log, slice, source) tuple, so there is deliberately no uniqueness on it.
/// * Plain scalar columns with no Prisma `@relation`, for the same TS2321 reason
/// * as `BookingAssetSource`. The migration SQL creates the foreign keys
/// * (`consumptionLogId`, `bookingId`, `assetId`, `organizationId` CASCADE;
/// * `bookingAssetId`, `bookingAssetSourceId` SET NULL) and the `quantity > 0`
/// * CHECK; the foreign keys are registered in `src/protected-indexes.ts`.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BookingDispositionShare")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "consumptionLogId", column_type = "Text")]
    pub consumption_log_id: String,
    #[sea_orm(column_name = "bookingId", column_type = "Text")]
    pub booking_id: String,
    #[sea_orm(column_name = "assetId", column_type = "Text")]
    pub asset_id: String,
    #[sea_orm(column_name = "bookingAssetId", column_type = "Text")]
    pub booking_asset_id: Option<String>,
    #[sea_orm(column_name = "bookingAssetSourceId", column_type = "Text")]
    pub booking_asset_source_id: Option<String>,
    pub quantity: i32,
    pub origin: DispositionShareOrigin,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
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
        Ok(self)
    }
}
