use super::meeting_processing_status::MeetingProcessingStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Meeting")]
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
    #[sea_orm(column_name = "calendarEventId", column_type = "Text")]
    pub calendar_event_id: String,
    #[sea_orm(column_name = "eventTitle", column_type = "Text")]
    pub event_title: String,
    #[sea_orm(column_name = "startTime", column_type = "custom(\"timestamp(3)\")")]
    pub start_time: DateTime,
    #[sea_orm(column_name = "endTime", column_type = "custom(\"timestamp(3)\")")]
    pub end_time: DateTime,
    #[sea_orm(column_type = "JsonBinary")]
    pub attendees: Json,
    #[sea_orm(column_name = "organizerEmail", column_type = "Text")]
    pub organizer_email: Option<String>,
    #[sea_orm(column_name = "joinOverride")]
    pub join_override: Option<bool>,
    #[sea_orm(column_name = "processingStatus", default_value = "PENDING")]
    pub processing_status: MeetingProcessingStatus,
    #[sea_orm(column_name = "processingAttempts", default_value = 0)]
    pub processing_attempts: i32,
    #[sea_orm(column_type = "JsonBinary")]
    pub summary: Option<Json>,
    #[sea_orm(
        column_name = "followUpDraftStartedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub follow_up_draft_started_at: Option<DateTime>,
    #[sea_orm(column_name = "followUpDraftId", column_type = "Text")]
    pub follow_up_draft_id: Option<String>,
    #[sea_orm(column_name = "recapSentAt", column_type = "custom(\"timestamp(3)\")")]
    pub recap_sent_at: Option<DateTime>,
    #[sea_orm(column_name = "recordingId", column_type = "Text")]
    pub recording_id: Option<String>,
    #[sea_orm(column_name = "emailAccountId", column_type = "Text")]
    pub email_account_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::meeting_recording::Entity",
        from = "Column::RecordingId",
        to = "super::meeting_recording::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "Meeting_recordingId_fkey"
    )]
    Recording,
    #[sea_orm(
        belongs_to = "super::email_account::Entity",
        from = "Column::EmailAccountId",
        to = "super::email_account::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Meeting_emailAccountId_fkey"
    )]
    EmailAccount,
}

impl Related<super::meeting_recording::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Recording.def()
    }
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
