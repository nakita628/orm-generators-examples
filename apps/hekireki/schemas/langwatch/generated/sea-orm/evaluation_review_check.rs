use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// What one daily check of an online evaluation counted (ADR-283): never a trace id or text.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "EvaluationReviewCheck")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    /// thumbs | rejudge
    #[sea_orm(column_type = "Text")]
    pub kind: String,
    /// The UTC day it ran, YYYY-MM-DD
    #[sea_orm(column_type = "Text")]
    pub day: String,
    /// The evaluator version it checked; null when the evaluation has none
    #[sea_orm(column_name = "evaluatorVersion")]
    pub evaluator_version: Option<i32>,
    pub compared: i32,
    pub agreed: i32,
    /// Why judging again ended early: budget | errors | no_model | no_results
    #[sea_orm(column_type = "Text")]
    pub note: Option<String>,
    #[sea_orm(column_name = "createdAt", column_type = "custom(\"timestamp(3)\")")]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
