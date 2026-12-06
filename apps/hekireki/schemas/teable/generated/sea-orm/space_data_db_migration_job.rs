use super::space_data_db_migration_job_state::SpaceDataDbMigrationJobState;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "space_data_db_migration_job")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub space_id: String,
    #[sea_orm(column_type = "Text")]
    pub source_connection_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub target_connection_id: Option<String>,
    #[sea_orm(column_type = "Text", default_value = "migrate-space")]
    pub target_mode: String,
    #[sea_orm(default_value = false)]
    pub switch_on_completion: bool,
    #[sea_orm(default_value = "pending")]
    pub state: SpaceDataDbMigrationJobState,
    #[sea_orm(column_type = "Text")]
    pub target_url_fingerprint: String,
    #[sea_orm(column_type = "Text")]
    pub target_internal_schema: String,
    #[sea_orm(column_type = "JsonBinary")]
    pub inventory: Option<Json>,
    #[sea_orm(column_type = "JsonBinary")]
    pub copy_stats: Option<Json>,
    #[sea_orm(column_type = "JsonBinary")]
    pub validation_stats: Option<Json>,
    #[sea_orm(column_type = "Text")]
    pub last_error: Option<String>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub started_at: Option<DateTime>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub completed_at: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub created_by: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_time: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub last_modified_time: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::space::Entity",
        from = "Column::SpaceId",
        to = "super::space::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "space_data_db_migration_job_space_id_fkey"
    )]
    Space,
    #[sea_orm(
        belongs_to = "super::data_db_connection::Entity",
        from = "Column::SourceConnectionId",
        to = "super::data_db_connection::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "space_data_db_migration_job_source_connection_id_fkey"
    )]
    SourceConnection,
    #[sea_orm(
        belongs_to = "super::data_db_connection::Entity",
        from = "Column::TargetConnectionId",
        to = "super::data_db_connection::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "space_data_db_migration_job_target_connection_id_fkey"
    )]
    TargetConnection,
}

impl Related<super::space::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Space.def()
    }
}

impl Related<super::data_db_connection::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SourceConnection.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.created_time.is_not_set() {
            self.created_time = Set(now.naive_utc());
        }
        if !self.last_modified_time.is_set() {
            self.last_modified_time = Set(Some(now.naive_utc()));
        }
        Ok(self)
    }
}
