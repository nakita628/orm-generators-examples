use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// The online evaluations a member lets a stronger model judge again; no row means off (ADR-283).
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "EvaluationAuditSwitch")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "enabledById", column_type = "Text")]
    pub enabled_by_id: String,
    #[sea_orm(column_name = "enabledAt", column_type = "custom(\"timestamp(3)\")")]
    pub enabled_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
