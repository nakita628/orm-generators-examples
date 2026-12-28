use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
/// of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "EvaluationAuditResult")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    /// The stored result that was judged again
    #[sea_orm(column_name = "evaluationId", column_type = "Text")]
    pub evaluation_id: String,
    #[sea_orm(column_name = "traceId", column_type = "Text")]
    pub trace_id: String,
    #[sea_orm(column_name = "evaluatorVersion")]
    pub evaluator_version: Option<i32>,
    #[sea_orm(column_type = "Text")]
    pub model: String,
    /// The UTC day it was judged again, YYYY-MM-DD
    #[sea_orm(column_type = "Text")]
    pub day: String,
    /// agrees | differs | not_compared
    #[sea_orm(column_type = "Text")]
    pub agreement: String,
    pub passed: Option<bool>,
    #[sea_orm(column_type = "Text")]
    pub label: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub error: Option<String>,
    #[sea_orm(column_name = "costUsd")]
    pub cost_usd: Option<f64>,
    #[sea_orm(column_name = "createdAt", column_type = "custom(\"timestamp(3)\")")]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
