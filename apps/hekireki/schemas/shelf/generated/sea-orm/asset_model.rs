use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// *
/// * A template/grouping entity for assets.
/// * Groups individual assets of the same type (e.g., "Dell Latitude 5550")
/// * and provides default field values when creating new assets from the model.
#[derive(Clone, Debug, PartialEq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "AssetModel")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_type = "Text")]
    pub description: Option<String>,
    /// Public URL (bucket `files`) of the model's cover image. Rendered by any
    /// asset of this model that has no image of its own. Public — and therefore
    /// never-expiring and cacheable — like Location.imageUrl; see
    /// resolveAssetImage() for the cascade.
    #[sea_orm(column_type = "Text")]
    pub image: Option<String>,
    /// Public URL of the 108px thumbnail generated alongside `image`. Used at
    /// list sizes so inheriting assets never render the full-size original.
    #[sea_orm(column_name = "thumbnailImage", column_type = "Text")]
    pub thumbnail_image: Option<String>,
    #[sea_orm(column_name = "defaultCategoryId", column_type = "Text")]
    pub default_category_id: Option<String>,
    #[sea_orm(column_name = "defaultValuation")]
    pub default_valuation: Option<f64>,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::category::Entity",
        from = "Column::DefaultCategoryId",
        to = "super::category::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "AssetModel_defaultCategoryId_fkey"
    )]
    DefaultCategory,
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "AssetModel_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "AssetModel_userId_fkey"
    )]
    CreatedBy,
    #[sea_orm(has_many = "super::asset_model_custom_field_default::Entity")]
    CustomFieldDefaults,
    #[sea_orm(has_many = "super::asset::Entity")]
    Assets,
    #[sea_orm(has_many = "super::booking_model_request::Entity")]
    ModelRequests,
}

impl Related<super::category::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DefaultCategory.def()
    }
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CreatedBy.def()
    }
}

impl Related<super::asset_model_custom_field_default::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CustomFieldDefaults.def()
    }
}

impl Related<super::asset::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Assets.def()
    }
}

impl Related<super::booking_model_request::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ModelRequests.def()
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
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
