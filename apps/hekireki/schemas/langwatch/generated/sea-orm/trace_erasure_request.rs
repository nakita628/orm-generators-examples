use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
/// asked, for whom, which projects and how far each owner got, folded from the request's events.
/// It holds no trace content.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TraceErasureRequest")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "requestedByUserId", column_type = "Text")]
    pub requested_by_user_id: String,
    #[sea_orm(column_type = "Text")]
    pub reference: Option<String>,
    #[sea_orm(column_name = "subjectKind", column_type = "Text")]
    pub subject_kind: String,
    #[sea_orm(column_name = "subjectUserId", column_type = "Text")]
    pub subject_user_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub source: String,
    #[sea_orm(
        column_name = "projectIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub project_ids: Vec<String>,
    #[sea_orm(column_name = "traceCount")]
    pub trace_count: i32,
    #[sea_orm(column_name = "erasedTraceCount", default_value = 0)]
    pub erased_trace_count: i32,
    #[sea_orm(column_type = "Text")]
    pub status: String,
    #[sea_orm(column_type = "JsonBinary")]
    pub progress: Json,
    #[sea_orm(column_type = "JsonBinary")]
    pub timeline: Json,
    #[sea_orm(column_name = "requestedAt", column_type = "custom(\"timestamp(3)\")")]
    pub requested_at: DateTime,
    #[sea_orm(
        column_name = "erasingStartedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub erasing_started_at: Option<DateTime>,
    #[sea_orm(column_name = "finishedAt", column_type = "custom(\"timestamp(3)\")")]
    pub finished_at: Option<DateTime>,
    #[sea_orm(column_name = "lastAppliedEventId", column_type = "Text")]
    pub last_applied_event_id: String,
    #[sea_orm(column_name = "lastAcceptedAt")]
    pub last_accepted_at: i64,
    #[sea_orm(column_name = "lastOccurredAt")]
    pub last_occurred_at: i64,
    #[sea_orm(column_name = "projectionVersion", column_type = "Text")]
    pub projection_version: String,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_name = "updatedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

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
