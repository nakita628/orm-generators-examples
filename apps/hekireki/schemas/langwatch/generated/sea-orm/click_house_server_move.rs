use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// An organization's move between ClickHouse servers, owned by process-stores: one row per
/// organization that ever moved. Which server serves it is `Organization.privateClickHouseLabel`.
/// Spec: specs/private-dataplane/clickhouse-live-switch.feature.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "ClickHouseServerMove")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    /// The label of the staged route the organization moves to or back from.
    #[sea_orm(column_type = "Text")]
    pub label: String,
    /// Grows with every change, so a process reports exactly the state it follows.
    pub number: i32,
    /// open | held
    #[sea_orm(column_type = "Text")]
    pub phase: String,
    /// When the hold began, and when any reader opens it again unless its driver renews it.
    #[sea_orm(column_name = "heldSince", column_type = "custom(\"timestamp(3)\")")]
    pub held_since: Option<DateTime>,
    #[sea_orm(column_name = "heldUntil", column_type = "custom(\"timestamp(3)\")")]
    pub held_until: Option<DateTime>,
    /// The database of aliases its writes go through; null while no move is prepared.
    #[sea_orm(column_name = "writeDatabase", column_type = "Text")]
    pub write_database: Option<String>,
    /// On a managed server, which has no alias tables: the role its writes name instead.
    #[sea_orm(column_name = "writeRole", column_type = "Text")]
    pub write_role: Option<String>,
    /// The role its writes name once a hold ran out, while the user's default role is closed.
    #[sea_orm(column_name = "returnRole", column_type = "Text")]
    pub return_role: Option<String>,
    /// out | back: the way `copiedSince` was copied, kept when a move is undone; null once switched.
    #[sea_orm(column_type = "Text")]
    pub direction: Option<String>,
    /// Why the state last changed, for the operator who reads it.
    #[sea_orm(column_type = "Text")]
    pub note: Option<String>,
    /// Every row written before this is on the other server; null until a full copy ended.
    #[sea_orm(column_name = "copiedSince", column_type = "custom(\"timestamp(3)\")")]
    pub copied_since: Option<DateTime>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_name = "updatedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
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
        if insert && self.updated_at.is_not_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
