use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One row per change to a skew protection threshold (the environment's, or one task's): set,
/// moved or cleared. Written in the same transaction as the change. Read by the Deployments
/// History popover.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SkewProtectionThresholdChange")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "environmentId", column_type = "Text")]
    pub environment_id: String,
    /// The task whose threshold changed. Null for the environment's threshold.
    #[sea_orm(column_name = "taskIdentifier", column_type = "Text")]
    pub task_identifier: Option<String>,
    /// "set" | "cleared" | "cleared-by-rollback"
    #[sea_orm(column_type = "Text")]
    pub kind: String,
    /// The threshold version the row is about (for a clear, the version that was cleared).
    #[sea_orm(column_type = "Text")]
    pub version: String,
    /// The current deployment's version when the change was made.
    #[sea_orm(column_name = "currentVersion", column_type = "Text")]
    pub current_version: Option<String>,
    /// "dashboard" | "api" | "rollback" | "migrated"
    #[sea_orm(column_type = "Text")]
    pub source: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: Option<String>,
    #[sea_orm(column_name = "apiKeyName", column_type = "Text")]
    pub api_key_name: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::runtime_environment::Entity",
        from = "Column::EnvironmentId",
        to = "super::runtime_environment::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SkewProtectionThresholdChange_environmentId_fkey"
    )]
    Environment,
}

impl Related<super::runtime_environment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Environment.def()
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
        Ok(self)
    }
}
