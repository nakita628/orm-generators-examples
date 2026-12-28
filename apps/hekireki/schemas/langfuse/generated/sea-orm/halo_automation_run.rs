use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "halo_automation_runs")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub automation_id: String,
    #[sea_orm(column_type = "Text")]
    pub occurrence_key: Option<String>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub scheduled_at: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub manually_triggered_by_user_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub instruction: String,
    #[sea_orm(column_type = "Text")]
    pub status: String,
    #[sea_orm(column_type = "Text")]
    pub reason: Option<String>,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "Text")]
    pub agent_run_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub agent_run_project_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::halo_automation::Entity",
        from = "Column::AutomationId",
        to = "super::halo_automation::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "halo_automation_runs_automation_id_fkey"
    )]
    Automation,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::ManuallyTriggeredByUserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "halo_automation_runs_manually_triggered_by_user_id_fkey"
    )]
    ManuallyTriggeredByUser,
    #[sea_orm(
        belongs_to = "super::in_app_agent_run::Entity",
        from = "(Column::AgentRunId, Column::AgentRunProjectId)",
        to = "(super::in_app_agent_run::Column::Id, super::in_app_agent_run::Column::ProjectId)",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "halo_automation_runs_agent_run_id_agent_run_project_id_fkey"
    )]
    AgentRun,
}

impl Related<super::halo_automation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Automation.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ManuallyTriggeredByUser.def()
    }
}

impl Related<super::in_app_agent_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AgentRun.def()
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
