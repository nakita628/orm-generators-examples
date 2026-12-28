use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One immutable snapshot of an evaluator; the Evaluator row is always the latest.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "EvaluatorVersion")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "evaluatorId", column_type = "Text")]
    pub evaluator_id: String,
    pub version: i32,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_type = "Text")]
    pub r#type: String,
    #[sea_orm(column_type = "JsonBinary")]
    pub config: Json,
    /// The engine this version snapshots (ADR-234); null for versions written before it.
    #[sea_orm(column_type = "JsonBinary")]
    pub engine: Option<Json>,
    #[sea_orm(column_name = "workflowId", column_type = "Text")]
    pub workflow_id: Option<String>,
    /// The workflow version this version runs; null runs the published one.
    #[sea_orm(column_name = "workflowVersionId", column_type = "Text")]
    pub workflow_version_id: Option<String>,
    #[sea_orm(column_name = "commitMessage", column_type = "Text")]
    pub commit_message: Option<String>,
    #[sea_orm(column_name = "authorId", column_type = "Text")]
    pub author_id: Option<String>,
    /// "user", "api_key" or "system": who wrote the version when authorId is null.
    #[sea_orm(column_name = "authorKind", column_type = "Text")]
    pub author_kind: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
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
        Ok(self)
    }
}
