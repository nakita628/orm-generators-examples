use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LiteLLM_ArtifactShareTable")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub artifact_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub user_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::lite_llm_artifact_table::Entity",
        from = "Column::ArtifactId",
        to = "super::lite_llm_artifact_table::Column::ArtifactId",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LiteLLM_ArtifactShareTable_artifact_id_fkey"
    )]
    Artifact,
    #[sea_orm(
        belongs_to = "super::lite_llm_user_table::Entity",
        from = "Column::UserId",
        to = "super::lite_llm_user_table::Column::UserId",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "LiteLLM_ArtifactShareTable_user_id_fkey"
    )]
    User,
}

impl Related<super::lite_llm_artifact_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Artifact.def()
    }
}

impl Related<super::lite_llm_user_table::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
