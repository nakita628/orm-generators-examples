use super::retention_entity::RetentionEntity;
use super::retention_run_kind::RetentionRunKind;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One sweep of one policy for one organisation: the History tab's rows. `finishedAt` stays null
/// while the run is in progress, or if it never finished.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "RetentionRun")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    pub entity: RetentionEntity,
    #[sea_orm(default_value = "sweep")]
    pub kind: RetentionRunKind,
    #[sea_orm(
        column_name = "startedAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub started_at: DateTime,
    #[sea_orm(column_name = "finishedAt", column_type = "custom(\"timestamp(3)\")")]
    pub finished_at: Option<DateTime>,
    #[sea_orm(column_name = "notifiedCount", default_value = 0)]
    pub notified_count: i32,
    /// Archived surveys, or deactivated members.
    #[sea_orm(column_name = "archivedCount", default_value = 0)]
    pub archived_count: i32,
    /// Deleted responses, or, on a purge run, deleted surveys.
    #[sea_orm(column_name = "deletedCount", default_value = 0)]
    pub deleted_count: i32,
    #[sea_orm(column_name = "skippedCount", default_value = 0)]
    pub skipped_count: i32,
    /// False when the run changed nothing. History hides those by default.
    #[sea_orm(column_name = "hasChanges", default_value = false)]
    pub has_changes: bool,
    /// Where the run's scan of candidates stopped for want of time, so the next run resumes there instead
    /// of rescanning the same first targets every night. Null when the scan reached the end.
    #[sea_orm(column_name = "scanCursor", column_type = "Text")]
    pub scan_cursor: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "RetentionRun_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(has_many = "super::retention_run_item::Entity")]
    Items,
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::retention_run_item::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Items.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.started_at.is_not_set() {
            self.started_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
