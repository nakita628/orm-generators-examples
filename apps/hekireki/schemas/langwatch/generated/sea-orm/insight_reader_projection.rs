use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
/// same stream: a personal insight's owner, or each member reading a team insight.
#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "InsightReaderProjection")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "insightId", column_type = "Text")]
    pub insight_id: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    #[sea_orm(column_name = "seenAt")]
    pub seen_at: Option<f64>,
    #[sea_orm(column_name = "archivedAt")]
    pub archived_at: Option<f64>,
    #[sea_orm(column_name = "keptAt")]
    pub kept_at: Option<f64>,
    /// Out of the reader's Inbox until then; NULL when not postponed.
    #[sea_orm(column_name = "postponedUntil")]
    pub postponed_until: Option<f64>,
    /// When they postponed it; NULL when not postponed.
    #[sea_orm(column_name = "postponedAt")]
    pub postponed_at: Option<f64>,
    /// Their last press or comment on the card: when, action | comment, and the action a
    /// press named (NULL for a comment). NULL until they made one.
    #[sea_orm(column_name = "actedAt")]
    pub acted_at: Option<f64>,
    #[sea_orm(column_name = "actionKind", column_type = "Text")]
    pub action_kind: Option<String>,
    #[sea_orm(column_name = "actionId", column_type = "Text")]
    pub action_id: Option<String>,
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
