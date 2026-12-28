use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One backfill of an online evaluation over the traces a project already stores: where it stands,
/// what it counted and spent, and how it ended (ADR-277).
#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "OnlineEvaluationBackfill")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    /// The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time
    #[sea_orm(unique)]
    #[sea_orm(column_name = "runningMonitorId", column_type = "Text")]
    pub running_monitor_id: Option<String>,
    /// The evaluator version that judges, null for an evaluation with no saved evaluator
    #[sea_orm(column_name = "evaluatorVersion")]
    pub evaluator_version: Option<i32>,
    /// The evaluation's updatedAt when the backfill started; an edit since stops it
    #[sea_orm(
        column_name = "monitorRevision",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub monitor_revision: DateTime,
    #[sea_orm(column_name = "fromAt", column_type = "custom(\"timestamp(3)\")")]
    pub from_at: DateTime,
    #[sea_orm(column_name = "toAt", column_type = "custom(\"timestamp(3)\")")]
    pub to_at: DateTime,
    /// running, done or stopped
    #[sea_orm(column_type = "Text")]
    pub status: String,
    /// user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled
    #[sea_orm(column_name = "stopReason", column_type = "Text")]
    pub stop_reason: Option<String>,
    /// The budget that stopped it by name, or the last error after 50 in a row
    #[sea_orm(column_name = "stopDetail", column_type = "Text")]
    pub stop_detail: Option<String>,
    /// The last trace read, newest first; null before the first page
    #[sea_orm(column_name = "cursorAt", column_type = "custom(\"timestamp(3)\")")]
    pub cursor_at: Option<DateTime>,
    #[sea_orm(column_name = "cursorTraceId", column_type = "Text")]
    pub cursor_trace_id: Option<String>,
    /// Every page was read; it ends once the sent traces settled
    #[sea_orm(column_name = "readAll", default_value = false)]
    pub read_all: bool,
    /// How many traces the preview said it would judge
    #[sea_orm(default_value = 0)]
    pub expected: i32,
    #[sea_orm(default_value = 0)]
    pub checked: i32,
    #[sea_orm(default_value = 0)]
    pub matched: i32,
    #[sea_orm(column_name = "alreadyJudged", default_value = 0)]
    pub already_judged: i32,
    #[sea_orm(default_value = 0)]
    pub sent: i32,
    #[sea_orm(default_value = 0)]
    pub judged: i32,
    #[sea_orm(default_value = 0)]
    pub skipped: i32,
    #[sea_orm(default_value = 0)]
    pub failed: i32,
    #[sea_orm(column_name = "errorStreak", default_value = 0)]
    pub error_streak: i32,
    #[sea_orm(column_name = "spentUsd", default_value = 0)]
    pub spent_usd: f64,
    /// The most it spends; null only for an evaluation that pays no judge
    #[sea_orm(column_name = "limitUsd")]
    pub limit_usd: Option<f64>,
    #[sea_orm(column_name = "createdById", column_type = "Text")]
    pub created_by_id: Option<String>,
    #[sea_orm(column_name = "createdAt", column_type = "custom(\"timestamp(3)\")")]
    pub created_at: DateTime,
    /// When a page was read or a trace settled last
    #[sea_orm(column_name = "progressedAt", column_type = "custom(\"timestamp(3)\")")]
    pub progressed_at: DateTime,
    #[sea_orm(column_name = "finishedAt", column_type = "custom(\"timestamp(3)\")")]
    pub finished_at: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
