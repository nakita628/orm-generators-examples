use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The online evaluation a project's topics are read from (at most one per project), and the move
/// from the daily topic clustering that created it: where its backfill got to and when it finished.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TopicDefaultEvaluation")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "evaluatorId", column_type = "Text")]
    pub evaluator_id: String,
    /// The move's derived online evaluation id, written with the row; null once the move finished without one.
    #[sea_orm(column_name = "monitorId", column_type = "Text")]
    pub monitor_id: Option<String>,
    /// Whether the move created its online evaluation; it creates it only while this is false.
    #[sea_orm(column_name = "monitorCreated", default_value = false)]
    pub monitor_created: bool,
    /// The backfill's window and last sent trace, `<since>..<before>|<ts>:<traceId>`; saved as
    /// `<since>..<before>|` when the evaluation is marked created, before the first page.
    #[sea_orm(column_name = "backfillAfter", column_type = "Text")]
    pub backfill_after: Option<String>,
    #[sea_orm(column_name = "movedAt", column_type = "custom(\"timestamp(3)\")")]
    pub moved_at: Option<DateTime>,
    /// Bumped by every write; a write lands only on the version its pass last read (ADR-266).
    #[sea_orm(default_value = 0)]
    pub version: i32,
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
