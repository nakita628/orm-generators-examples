use super::run_queue_placement_reason::RunQueuePlacementReason;
use super::run_queue_placement_state::RunQueuePlacementState;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Run-queue partition of each environment placed away from today's node (partition 0).
/// No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
/// A row is created by a unique insert and changed only by
/// compare-and-set on `epoch`.
/// No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
/// environment is placed before its API key can reach any process. A row turns STABLE
/// only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
/// rows left in PLACING, including ones whose environment was never created.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "RunQueuePlacement")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "environmentId", column_type = "Text")]
    pub environment_id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    pub partition: i32,
    #[sea_orm(default_value = 1)]
    pub epoch: i32,
    pub state: RunQueuePlacementState,
    pub reason: RunQueuePlacementReason,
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
