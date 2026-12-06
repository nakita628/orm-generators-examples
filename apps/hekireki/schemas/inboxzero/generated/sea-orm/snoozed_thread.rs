use super::snoozed_thread_status::SnoozedThreadStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SnoozedThread")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "threadId", column_type = "Text")]
    pub thread_id: String,
    #[sea_orm(column_name = "scheduledFor", column_type = "custom(\"timestamp(3)\")")]
    pub scheduled_for: DateTime,
    #[sea_orm(default_value = "PENDING")]
    pub status: SnoozedThreadStatus,
    #[sea_orm(column_name = "clientMutationId", column_type = "Text")]
    pub client_mutation_id: Option<String>,
    #[sea_orm(column_name = "clientMutationPayloadHash", column_type = "Text")]
    pub client_mutation_payload_hash: Option<String>,
    #[sea_orm(column_name = "archiveStarted", default_value = false)]
    pub archive_started: bool,
    #[sea_orm(
        column_name = "archiveClaimedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub archive_claimed_at: Option<DateTime>,
    #[sea_orm(column_name = "pendingArchiveMessageId", column_type = "Text")]
    pub pending_archive_message_id: Option<String>,
    #[sea_orm(
        column_name = "pendingArchiveDispatchedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub pending_archive_dispatched_at: Option<DateTime>,
    #[sea_orm(column_name = "archiveFolderId", column_type = "Text")]
    pub archive_folder_id: Option<String>,
    #[sea_orm(column_name = "inboxFolderId", column_type = "Text")]
    pub inbox_folder_id: Option<String>,
    #[sea_orm(
        column_name = "restoreMessageIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub restore_message_ids: Vec<String>,
    #[sea_orm(column_name = "targetOutcomes", column_type = "JsonBinary")]
    pub target_outcomes: Option<Json>,
    #[sea_orm(
        column_name = "pendingRollbackMessageIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub pending_rollback_message_ids: Vec<String>,
    #[sea_orm(
        column_name = "rollbackDispatchedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub rollback_dispatched_at: Option<DateTime>,
    #[sea_orm(
        column_name = "rollbackArchiveObservedIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub rollback_archive_observed_ids: Vec<String>,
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
        fk_name = "SnoozedThread_emailAccountId_fkey"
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
    async fn before_save<C>(mut self, _db: &C, _insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
