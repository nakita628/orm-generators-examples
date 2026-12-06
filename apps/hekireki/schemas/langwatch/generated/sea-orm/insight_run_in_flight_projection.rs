use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// A daily insights schedule's last run that started, folded from its run events (modules/insight,
/// ADR-004): in flight until it settles, then the last run: its start and how it ended.
#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "InsightRunInFlightProjection")]
pub struct Model {
    /// The schedule id, which is also its aggregate id.
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    /// The last run that started, its Langy conversation and when. NULL until one started.
    #[sea_orm(column_name = "runId", column_type = "Text")]
    pub run_id: Option<String>,
    #[sea_orm(column_name = "conversationId", column_type = "Text")]
    pub conversation_id: Option<String>,
    #[sea_orm(column_name = "startedAt")]
    pub started_at: Option<f64>,
    /// The last run that settled, started or not, and how it ended. NULL until one did.
    #[sea_orm(column_name = "lastSettledRunId", column_type = "Text")]
    pub last_settled_run_id: Option<String>,
    #[sea_orm(column_name = "lastRunAt")]
    pub last_run_at: Option<f64>,
    /// filed | nothing | failed | skipped
    #[sea_orm(column_name = "lastRunOutcome", column_type = "Text")]
    pub last_run_outcome: Option<String>,
    #[sea_orm(column_name = "lastRunReason", column_type = "Text")]
    pub last_run_reason: Option<String>,
    #[sea_orm(column_name = "lastRunFiled")]
    pub last_run_filed: Option<i32>,
    /// How many insights the run found still true and renewed.
    #[sea_orm(column_name = "lastRunRenewed")]
    pub last_run_renewed: Option<i32>,
    #[sea_orm(column_name = "lastRunConversationId", column_type = "Text")]
    pub last_run_conversation_id: Option<String>,
    /// The newest run the row took, started or settled: its id, its slot and when it started
    /// (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
    #[sea_orm(column_name = "newestRunId", column_type = "Text")]
    pub newest_run_id: Option<String>,
    #[sea_orm(column_name = "newestRunSlot")]
    pub newest_run_slot: Option<f64>,
    #[sea_orm(column_name = "newestRunSince")]
    pub newest_run_since: Option<f64>,
    /// The last settled run's slot and when it started (NULL on a run that did not carry it). An
    /// outcome of a run older than it leaves the row. NULL until one settled.
    #[sea_orm(column_name = "lastSettledRunSlot")]
    pub last_settled_run_slot: Option<f64>,
    #[sea_orm(column_name = "lastSettledRunSince")]
    pub last_settled_run_since: Option<f64>,
    /// When the last settled run's turn started. NULL on a run that never started.
    #[sea_orm(column_name = "lastSettledRunStartedAt")]
    pub last_settled_run_started_at: Option<f64>,
    /// The run a newer run's start took the place of before it settled, and when its turn
    /// started, so its own outcome still reads its start. NULL until a start took one's place.
    #[sea_orm(column_name = "overtakenRunId", column_type = "Text")]
    pub overtaken_run_id: Option<String>,
    #[sea_orm(column_name = "overtakenRunStartedAt")]
    pub overtaken_run_started_at: Option<f64>,
    #[sea_orm(column_name = "createdAt")]
    pub created_at: f64,
    #[sea_orm(column_name = "updatedAt")]
    pub updated_at: f64,
    #[sea_orm(column_name = "occurredAt")]
    pub occurred_at: f64,
    #[sea_orm(column_name = "acceptedAt")]
    pub accepted_at: f64,
    #[sea_orm(column_name = "lastEventId", column_type = "Text")]
    pub last_event_id: String,
    #[sea_orm(column_name = "projectionVersion", column_type = "Text")]
    pub projection_version: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
