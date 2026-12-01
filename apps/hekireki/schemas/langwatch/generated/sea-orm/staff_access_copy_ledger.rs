use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The organization copy ledger (staff-access module ADR-002): which source object a copy made
/// which target object from, so a rerun into the same organization adds only what is new.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "StaffAccessCopyLedger")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "requestId", column_type = "Text")]
    pub request_id: String,
    #[sea_orm(column_name = "sourceOrganizationId", column_type = "Text")]
    pub source_organization_id: String,
    #[sea_orm(column_name = "targetOrganizationId", column_type = "Text")]
    pub target_organization_id: String,
    #[sea_orm(column_type = "Text")]
    pub kind: String,
    #[sea_orm(column_name = "sourceId", column_type = "Text")]
    pub source_id: String,
    /// Null while the source is reserved and its target is not made yet.
    #[sea_orm(column_name = "targetId", column_type = "Text")]
    pub target_id: Option<String>,
    #[sea_orm(column_name = "sourceProjectId", column_type = "Text")]
    pub source_project_id: String,
    #[sea_orm(column_name = "targetProjectId", column_type = "Text")]
    pub target_project_id: Option<String>,
    /// Why the made target is short of its source, e.g. a prompt missing later versions.
    #[sea_orm(column_type = "Text")]
    pub incomplete: Option<String>,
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
