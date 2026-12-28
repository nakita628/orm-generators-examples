use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One batch of an online evaluation's results that people reviewed, and what each of them said
/// (ADR-283). It holds ids and the answers given, never trace text.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "EvaluationReviewBatch")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    /// The evaluator version every result in the batch was judged with; null when it has none
    #[sea_orm(column_name = "evaluatorVersion")]
    pub evaluator_version: Option<i32>,
    /// [{ evaluationId, traceId, passed, score, label }]
    #[sea_orm(column_type = "JsonBinary")]
    pub items: Json,
    /// By evaluation id: { outcome, userId, annotationId, at }
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub reviews: Json,
    #[sea_orm(column_name = "createdById", column_type = "Text")]
    pub created_by_id: String,
    #[sea_orm(column_name = "createdAt", column_type = "custom(\"timestamp(3)\")")]
    pub created_at: DateTime,
    #[sea_orm(column_name = "closedAt", column_type = "custom(\"timestamp(3)\")")]
    pub closed_at: Option<DateTime>,
    /// The monitor's id while the batch is open and null after, so only one is open at a time
    #[sea_orm(unique)]
    #[sea_orm(column_name = "openMonitorId", column_type = "Text")]
    pub open_monitor_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
