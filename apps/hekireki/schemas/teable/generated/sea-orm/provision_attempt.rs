use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Durable ownership evidence for one in-flight v1 provisioning attempt.
/// A stale row is the only proof the reconciler accepts that the writer which
/// left a resource `pending` is gone; a `pending` resource without one has an
/// unknown owner and is never converged automatically.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "provision_attempt")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub resource_type: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub resource_id: String,
    #[sea_orm(column_type = "Text")]
    pub base_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub attempt_id: String,
    #[sea_orm(column_type = "Text")]
    pub owner: String,
    #[sea_orm(
        column_type = "TimestampWithTimeZone",
        default_expr = "Expr::current_timestamp()"
    )]
    pub started_time: DateTimeWithTimeZone,
    #[sea_orm(
        column_type = "TimestampWithTimeZone",
        default_expr = "Expr::current_timestamp()"
    )]
    pub heartbeat_time: DateTimeWithTimeZone,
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
        if insert && self.started_time.is_not_set() {
            self.started_time = Set(now.fixed_offset());
        }
        if insert && self.heartbeat_time.is_not_set() {
            self.heartbeat_time = Set(now.fixed_offset());
        }
        Ok(self)
    }
}
