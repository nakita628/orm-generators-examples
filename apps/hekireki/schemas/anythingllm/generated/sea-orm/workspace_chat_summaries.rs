use super::prisma_date_time::PrismaDateTime;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "workspace_chat_summaries")]
pub struct Model {
    #[sea_orm(primary_key)]
    pub id: i32,
    pub workspace_id: i32,
    pub thread_id: Option<i32>,
    pub user_id: Option<i32>,
    #[sea_orm(column_type = "Text")]
    pub summary: String,
    pub last_chat_id: i32,
    pub marker_chat_id: Option<i32>,
    #[sea_orm(default_value = 0)]
    pub chat_count: i32,
    #[sea_orm(default_value = 0)]
    pub original_tokens: i32,
    #[sea_orm(default_value = 0)]
    pub summary_tokens: i32,
    #[sea_orm(default_expr = "Expr::current_timestamp()")]
    pub created_at: PrismaDateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::workspaces::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspaces::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "workspace_chat_summaries_workspace_id_fkey"
    )]
    Workspace,
    #[sea_orm(
        belongs_to = "super::workspace_threads::Entity",
        from = "Column::ThreadId",
        to = "super::workspace_threads::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "workspace_chat_summaries_thread_id_fkey"
    )]
    Thread,
    #[sea_orm(
        belongs_to = "super::users::Entity",
        from = "Column::UserId",
        to = "super::users::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "workspace_chat_summaries_user_id_fkey"
    )]
    User,
}

impl Related<super::workspaces::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspace.def()
    }
}

impl Related<super::workspace_threads::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Thread.def()
    }
}

impl Related<super::users::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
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
            self.created_at = Set(now.into());
        }
        Ok(self)
    }
}
