use super::automation_run_status::AutomationRunStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "AutomationRun")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "automationId", column_type = "Text")]
    pub automation_id: String,
    #[sea_orm(column_name = "integrationId", column_type = "Text")]
    pub integration_id: String,
    #[sea_orm(column_type = "Text")]
    pub platform: String,
    #[sea_orm(column_name = "accountId", column_type = "Text")]
    pub account_id: String,
    #[sea_orm(column_name = "postId", column_type = "Text")]
    pub post_id: Option<String>,
    #[sea_orm(column_name = "releaseId", column_type = "Text")]
    pub release_id: String,
    #[sea_orm(column_name = "eventId", column_type = "Text")]
    pub event_id: String,
    #[sea_orm(column_name = "senderId", column_type = "Text")]
    pub sender_id: String,
    #[sea_orm(column_name = "senderName", column_type = "Text")]
    pub sender_name: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub text: String,
    #[sea_orm(default_value = "QUEUED")]
    pub status: AutomationRunStatus,
    #[sea_orm(column_type = "Text")]
    pub reason: Option<String>,
    #[sea_orm(column_name = "replyId", column_type = "Text")]
    pub reply_id: Option<String>,
    #[sea_orm(column_name = "messageId", column_type = "Text")]
    pub message_id: Option<String>,
    #[sea_orm(column_name = "recipientId", column_type = "Text")]
    pub recipient_id: Option<String>,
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
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::automation::Entity",
        from = "Column::AutomationId",
        to = "super::automation::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "AutomationRun_automationId_fkey"
    )]
    Automation,
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Restrict",
        fk_name = "AutomationRun_organizationId_fkey"
    )]
    Organization,
}

impl Related<super::automation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Automation.def()
    }
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    fn new() -> Self {
        Self {
            id: Set(uuid::Uuid::new_v4().to_string()),
            ..ActiveModelTrait::default()
        }
    }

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
