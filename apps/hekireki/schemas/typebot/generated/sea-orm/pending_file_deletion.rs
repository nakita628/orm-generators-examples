use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PendingFileDeletion")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(column_name = "typebotId", column_type = "Text")]
    pub typebot_id: String,
    #[sea_orm(column_name = "resultIds", column_type = "JsonBinary")]
    pub result_ids: Json,
    #[sea_orm(column_name = "deleteBot")]
    pub delete_bot: bool,
    #[sea_orm(column_name = "exportVersion", column_type = "Text")]
    pub export_version: Option<String>,
    #[sea_orm(column_type = "JsonBinary")]
    pub stores: Json,
    #[sea_orm(default_value = false)]
    pub recheck: bool,
    #[sea_orm(
        column_name = "nextAttemptAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub next_attempt_at: DateTime,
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
        if insert && self.next_attempt_at.is_not_set() {
            self.next_attempt_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
