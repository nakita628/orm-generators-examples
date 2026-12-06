use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// This is used for triggerAndWait and batchTriggerAndWait. The taskRun is the child task, it points at a parent attempt or a batch
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TaskRunDependency")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "taskRunId", column_type = "Text")]
    pub task_run_id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "checkpointEventId", column_type = "Text")]
    pub checkpoint_event_id: Option<String>,
    #[sea_orm(column_name = "dependentAttemptId", column_type = "Text")]
    pub dependent_attempt_id: Option<String>,
    #[sea_orm(column_name = "dependentBatchRunId", column_type = "Text")]
    pub dependent_batch_run_id: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "resumedAt", column_type = "custom(\"timestamp(3)\")")]
    pub resumed_at: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::task_run::Entity",
        from = "Column::TaskRunId",
        to = "super::task_run::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "TaskRunDependency_taskRunId_fkey"
    )]
    TaskRun,
    #[sea_orm(
        belongs_to = "super::checkpoint_restore_event::Entity",
        from = "Column::CheckpointEventId",
        to = "super::checkpoint_restore_event::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "TaskRunDependency_checkpointEventId_fkey"
    )]
    CheckpointEvent,
    #[sea_orm(
        belongs_to = "super::task_run_attempt::Entity",
        from = "Column::DependentAttemptId",
        to = "super::task_run_attempt::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "TaskRunDependency_dependentAttemptId_fkey"
    )]
    DependentAttempt,
    #[sea_orm(
        belongs_to = "super::batch_task_run::Entity",
        from = "Column::DependentBatchRunId",
        to = "super::batch_task_run::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "TaskRunDependency_dependentBatchRunId_fkey"
    )]
    DependentBatchRun,
}

impl Related<super::task_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskRun.def()
    }
}

impl Related<super::checkpoint_restore_event::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CheckpointEvent.def()
    }
}

impl Related<super::task_run_attempt::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DependentAttempt.def()
    }
}

impl Related<super::batch_task_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DependentBatchRun.def()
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
