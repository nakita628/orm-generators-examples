use super::job_execution_status::JobExecutionStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "job_executions")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTime,
    #[sea_orm(column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_type = "Text")]
    pub job_configuration_id: String,
    #[sea_orm(column_type = "Text")]
    pub job_template_id: Option<String>,
    pub status: JobExecutionStatus,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub start_time: Option<DateTime>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub end_time: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub error: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub job_input_trace_id: Option<String>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub job_input_trace_timestamp: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub job_input_observation_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub job_input_dataset_item_id: Option<String>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub job_input_dataset_item_valid_from: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub job_output_score_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub execution_trace_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "job_executions_project_id_fkey"
    )]
    Project,
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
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
