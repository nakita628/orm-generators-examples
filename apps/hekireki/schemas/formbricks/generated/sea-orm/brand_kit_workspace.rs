use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// A workspace a brand kit with `workspaces` availability is available in.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BrandKitWorkspace")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "brandKitId", column_type = "Text")]
    pub brand_kit_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::brand_kit::Entity",
        from = "Column::BrandKitId",
        to = "super::brand_kit::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "BrandKitWorkspace_brandKitId_fkey"
    )]
    BrandKit,
    #[sea_orm(
        belongs_to = "super::workspace::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspace::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "BrandKitWorkspace_workspaceId_fkey"
    )]
    Workspace,
}

impl Related<super::brand_kit::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BrandKit.def()
    }
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspace.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
