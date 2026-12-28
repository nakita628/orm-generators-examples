use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "DomainClaim")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(column_type = "Text")]
    pub domain: String,
    #[sea_orm(column_type = "Text", default_value = "pending")]
    pub status: String,
    #[sea_orm(column_name = "verifiedAt", column_type = "custom(\"timestamptz(3)\")")]
    pub verified_at: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_name = "verifiedVia", column_type = "Text")]
    pub verified_via: Option<String>,
    #[sea_orm(column_name = "verifiedValue", column_type = "Text")]
    pub verified_value: Option<String>,
    #[sea_orm(
        column_name = "lastCheckedAt",
        column_type = "custom(\"timestamptz(3)\")"
    )]
    pub last_checked_at: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_name = "lastError", column_type = "Text")]
    pub last_error: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamptz(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTimeWithTimeZone,
    #[sea_orm(
        column_name = "updatedAt",
        column_type = "custom(\"timestamptz(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTimeWithTimeZone,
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
            self.created_at = Set(now.fixed_offset());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.fixed_offset());
        }
        Ok(self)
    }
}
