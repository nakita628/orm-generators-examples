use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
/// enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
/// which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "WorkflowSchedule")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "workflowId", column_type = "Text")]
    pub workflow_id: String,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    /// The next scheduled time; moved on by the tick, only from the value it read.
    #[sea_orm(column_name = "nextRunAt", column_type = "custom(\"timestamp(3)\")")]
    pub next_run_at: DateTime,
    #[sea_orm(column_name = "lastRunId", column_type = "Text")]
    pub last_run_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::workflow::Entity",
        from = "Column::WorkflowId",
        to = "super::workflow::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkflowSchedule_workflowId_fkey"
    )]
    Workflow,
    #[sea_orm(
        belongs_to = "super::workspace::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspace::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkflowSchedule_workspaceId_fkey"
    )]
    Workspace,
    #[sea_orm(
        belongs_to = "super::workflow_run::Entity",
        from = "Column::LastRunId",
        to = "super::workflow_run::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "WorkflowSchedule_lastRunId_fkey"
    )]
    LastRun,
}

impl Related<super::workflow::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workflow.def()
    }
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspace.def()
    }
}

impl Related<super::workflow_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::LastRun.def()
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
