use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The trail: one row per call a staff session made, written before its handler ran.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "StaffAccessEvent")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "requestId", column_type = "Text")]
    pub request_id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub at: DateTime,
    #[sea_orm(column_type = "Text")]
    pub method: String,
    #[sea_orm(column_type = "Text")]
    pub path: String,
    #[sea_orm(column_type = "Text")]
    pub operation: String,
    /// The ops function called, its input as JSON, and how many rows it answered.
    #[sea_orm(column_name = "functionName", column_type = "Text")]
    pub function_name: Option<String>,
    #[sea_orm(column_name = "functionInput", column_type = "Text")]
    pub function_input: Option<String>,
    #[sea_orm(column_name = "rowCount")]
    pub row_count: Option<i32>,
    #[sea_orm(column_type = "Array(RcOrArc::new(ColumnType::Text))")]
    pub permissions: Vec<String>,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: Option<String>,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: Option<String>,
    pub status: Option<i32>,
    #[sea_orm(column_name = "errorCode", column_type = "Text")]
    pub error_code: Option<String>,
    #[sea_orm(column_name = "durationMs")]
    pub duration_ms: Option<i32>,
    #[sea_orm(column_name = "ipAddress", column_type = "Text")]
    pub ip_address: Option<String>,
    #[sea_orm(column_name = "userAgent", column_type = "Text")]
    pub user_agent: Option<String>,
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
        if insert && self.at.is_not_set() {
            self.at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
