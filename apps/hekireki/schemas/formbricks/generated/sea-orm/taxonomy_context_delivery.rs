use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Durable delivery metadata, owned by the dataset. Failure never pauses classification.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "TaxonomyContextDelivery")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "feedbackDirectoryId", column_type = "Text")]
    pub feedback_directory_id: String,
    #[sea_orm(column_name = "desiredVersion", default_value = 1)]
    pub desired_version: i32,
    #[sea_orm(column_name = "desiredGraphId", column_type = "Text")]
    pub desired_graph_id: String,
    #[sea_orm(column_name = "desiredGraphRevision")]
    pub desired_graph_revision: i32,
    #[sea_orm(column_name = "appliedVersion", default_value = 0)]
    pub applied_version: i32,
    #[sea_orm(column_name = "appliedGraphId", column_type = "Text")]
    pub applied_graph_id: Option<String>,
    #[sea_orm(column_name = "appliedGraphRevision")]
    pub applied_graph_revision: Option<i32>,
    #[sea_orm(column_name = "appliedContentHash", column_type = "Text")]
    pub applied_content_hash: Option<String>,
    #[sea_orm(default_value = 0)]
    pub attempts: i32,
    #[sea_orm(
        column_name = "nextAttemptAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub next_attempt_at: DateTime,
    #[sea_orm(column_name = "leaseToken", column_type = "Text")]
    pub lease_token: Option<String>,
    #[sea_orm(
        column_name = "leaseExpiresAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub lease_expires_at: Option<DateTime>,
    #[sea_orm(
        column_name = "correlationId",
        column_type = "Text",
        default_expr = "Expr::cust(\"(gen_random_uuid())::text\")"
    )]
    pub correlation_id: String,
    #[sea_orm(column_name = "lastFailureCategory", column_type = "Text")]
    pub last_failure_category: Option<String>,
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
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::feedback_directory::Entity",
        from = "Column::FeedbackDirectoryId",
        to = "super::feedback_directory::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "TaxonomyContextDelivery_feedbackDirectoryId_fkey"
    )]
    FeedbackDirectory,
}

impl Related<super::feedback_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackDirectory.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.next_attempt_at.is_not_set() {
            self.next_attempt_at = Set(now.naive_utc());
        }
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
