use super::automation_job_run_status::AutomationJobRunStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "AutomationJobRun")]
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
    #[sea_orm(default_value = "PENDING")]
    pub status: AutomationJobRunStatus,
    #[sea_orm(column_name = "scheduledFor", column_type = "custom(\"timestamp(3)\")")]
    pub scheduled_for: DateTime,
    #[sea_orm(column_name = "processedAt", column_type = "custom(\"timestamp(3)\")")]
    pub processed_at: Option<DateTime>,
    #[sea_orm(default_value = 0)]
    pub attempts: i32,
    #[sea_orm(column_name = "outboundMessage", column_type = "Text")]
    pub outbound_message: Option<String>,
    #[sea_orm(column_name = "providerMessageId", column_type = "Text")]
    pub provider_message_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub error: Option<String>,
    #[sea_orm(column_name = "automationJobId", column_type = "Text")]
    pub automation_job_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::automation_job::Entity",
        from = "Column::AutomationJobId",
        to = "super::automation_job::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "AutomationJobRun_automationJobId_fkey"
    )]
    AutomationJob,
}

impl Related<super::automation_job::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AutomationJob.def()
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
