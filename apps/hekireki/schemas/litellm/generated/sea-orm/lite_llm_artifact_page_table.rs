use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LiteLLM_ArtifactPageTable")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub artifact_id: String,
    #[sea_orm(column_name = "html", column_type = "Text")]
    pub content: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::lite_llm_artifact_table::Entity",
        from = "Column::ArtifactId",
        to = "super::lite_llm_artifact_table::Column::ArtifactId",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LiteLLM_ArtifactPageTable_artifact_id_fkey"
    )]
    Artifact,
}

impl Related<super::lite_llm_artifact_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Artifact.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
