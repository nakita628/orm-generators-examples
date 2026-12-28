use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "report_version_documents")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub report_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "report_version")]
    pub version: i32,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub document_id: String,
    #[sea_orm(column_type = "Text")]
    pub title: String,
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub properties: Json,
    #[sea_orm(column_type = "JsonBinary")]
    pub blocks: Json,
    /// Tombstone: if this is the latest row at or before the requested revision,
    /// omit the document rather than falling back to an older row.
    #[sea_orm(default_value = false)]
    pub deleted: bool,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::report_version::Entity",
        from = "(Column::ReportId, Column::Version)",
        to = "(super::report_version::Column::ReportId, super::report_version::Column::Version)",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "report_version_documents_report_id_report_version_fkey"
    )]
    ReportVersion,
}

impl Related<super::report_version::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ReportVersion.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
