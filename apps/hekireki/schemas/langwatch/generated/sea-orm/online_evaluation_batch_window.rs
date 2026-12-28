use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One window of a batch-level online evaluation: what it matched and sent, and how it ended
/// (ADR-261). The window's end identifies it; a row is claimed before the window runs.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "OnlineEvaluationBatchWindow")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    #[sea_orm(column_name = "periodStart", column_type = "custom(\"timestamp(3)\")")]
    pub period_start: DateTime,
    #[sea_orm(column_name = "periodEnd", column_type = "custom(\"timestamp(3)\")")]
    pub period_end: DateTime,
    /// running, judged, capped, limited, failed or crashed
    #[sea_orm(column_type = "Text")]
    pub status: String,
    #[sea_orm(default_value = 0)]
    pub matched: i32,
    #[sea_orm(default_value = 0)]
    pub sent: i32,
    #[sea_orm(column_type = "Text")]
    pub error: Option<String>,
    #[sea_orm(column_name = "startedAt", column_type = "custom(\"timestamp(3)\")")]
    pub started_at: DateTime,
    #[sea_orm(column_name = "finishedAt", column_type = "custom(\"timestamp(3)\")")]
    pub finished_at: Option<DateTime>,
    /// When the batch clock recorded that the window's results settled (ADR-263)
    #[sea_orm(column_name = "reportedAt", column_type = "custom(\"timestamp(3)\")")]
    pub reported_at: Option<DateTime>,
    /// Its late traces are judged up to this time (ADR-261); null on an older release's window
    #[sea_orm(column_name = "lateReadAt", column_type = "custom(\"timestamp(3)\")")]
    pub late_read_at: Option<DateTime>,
    /// The late traces, or their conversations, that matched and sent already count (ADR-261)
    #[sea_orm(
        column_name = "lateItems",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub late_items: Vec<String>,
    /// The last trace a full read of its late traces reached, and when the read began (ADR-261)
    #[sea_orm(column_name = "lateAfterTraceId", column_type = "Text")]
    pub late_after_trace_id: Option<String>,
    #[sea_orm(column_name = "lateSinceAt", column_type = "custom(\"timestamp(3)\")")]
    pub late_since_at: Option<DateTime>,
    /// Whether its items are conversations; null on an older release's window: traces
    #[sea_orm(column_name = "byConversation")]
    pub by_conversation: Option<bool>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
