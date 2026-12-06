use super::thread_tracker_type::ThreadTrackerType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "ThreadTracker")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "sentAt", column_type = "custom(\"timestamp(3)\")")]
    pub sent_at: DateTime,
    #[sea_orm(column_name = "threadId", column_type = "Text")]
    pub thread_id: String,
    #[sea_orm(column_name = "messageId", column_type = "Text")]
    pub message_id: String,
    #[sea_orm(default_value = false)]
    pub resolved: bool,
    pub r#type: ThreadTrackerType,
    #[sea_orm(
        column_name = "followUpAppliedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub follow_up_applied_at: Option<DateTime>,
    #[sea_orm(column_name = "followUpDraftId", column_type = "Text")]
    pub follow_up_draft_id: Option<String>,
    #[sea_orm(column_name = "followUpDraftContent", column_type = "Text")]
    pub follow_up_draft_content: Option<String>,
    #[sea_orm(
        column_name = "followUpDraftCreatedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub follow_up_draft_created_at: Option<DateTime>,
    #[sea_orm(column_name = "followUpNotifications", column_type = "JsonBinary")]
    pub follow_up_notifications: Option<Json>,
    #[sea_orm(column_name = "emailAccountId", column_type = "Text")]
    pub email_account_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::email_account::Entity",
        from = "Column::EmailAccountId",
        to = "super::email_account::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "ThreadTracker_emailAccountId_fkey"
    )]
    EmailAccount,
}

impl Related<super::email_account::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EmailAccount.def()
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
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
