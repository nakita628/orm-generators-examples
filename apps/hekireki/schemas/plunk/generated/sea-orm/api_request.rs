use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "api_requests")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub method: String,
    #[sea_orm(column_type = "Text")]
    pub path: String,
    #[sea_orm(column_name = "statusCode")]
    pub status_code: i32,
    pub duration: i32,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: Option<String>,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: Option<String>,
    #[sea_orm(column_name = "authType", column_type = "Text")]
    pub auth_type: Option<String>,
    /// Secret key that made the request. No foreign key: key rows are never deleted. Its index
    /// (apiKeyId, createdAt DESC) is built by the background index builder.
    #[sea_orm(column_name = "apiKeyId", column_type = "Text")]
    pub api_key_id: Option<String>,
    /// AI app connection that made the request. No foreign key, like apiKeyId.
    #[sea_orm(column_name = "mcpConnectionId", column_type = "Text")]
    pub mcp_connection_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub ip: Option<String>,
    #[sea_orm(column_name = "userAgent", column_type = "Text")]
    pub user_agent: Option<String>,
    #[sea_orm(column_name = "errorCode", column_type = "Text")]
    pub error_code: Option<String>,
    #[sea_orm(column_name = "errorMessage", column_type = "Text")]
    pub error_message: Option<String>,
    #[sea_orm(column_name = "requestSize")]
    pub request_size: Option<i32>,
    #[sea_orm(column_name = "responseSize")]
    pub response_size: Option<i32>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "api_requests_projectId_fkey"
    )]
    Project,
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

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
