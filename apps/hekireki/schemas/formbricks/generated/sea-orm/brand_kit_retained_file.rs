use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// A public file a deleted workspace left in storage because a kit still showed it. The storage route
/// serves it for the kit by this key, so it never scans kits per request.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BrandKitRetainedFile")]
pub struct Model {
    /// The object key as the storage route reads it: `{workspace or environment id}/public/{file name}`.
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "storageKey", column_type = "Text")]
    pub storage_key: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "brandKitId", column_type = "Text")]
    pub brand_kit_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::brand_kit::Entity",
        from = "Column::BrandKitId",
        to = "super::brand_kit::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "BrandKitRetainedFile_brandKitId_fkey"
    )]
    BrandKit,
}

impl Related<super::brand_kit::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BrandKit.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
