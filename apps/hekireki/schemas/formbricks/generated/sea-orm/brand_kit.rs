use super::brand_kit_availability::BrandKitAvailability;
use super::brand_kit_logo_placement::BrandKitLogoPlacement;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A brand kit (GLOSSARY "Brand kit", ADR-0067): an organization-level look that surveys use. Every
/// survey stores its kit; a workspace stores its Workspace default kit; an organization may store an
/// Organization default kit.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BrandKit")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    /// [Styling] The theme, in the workspace styling shape. `allowStyleOverwrite` is the kit's
    /// "Allow survey-level styling" lock: false locks the kit, which then ignores Survey-level styling.
    #[sea_orm(
        column_type = "JsonBinary",
        default_value = "{\"allowStyleOverwrite\":true}"
    )]
    pub styling: Json,
    /// [Logo] The kit's logo. null = none.
    #[sea_orm(column_type = "JsonBinary")]
    pub logo: Option<Json>,
    /// [CustomCssStored] The kit's custom CSS, light and dark, written only by the shared save service.
    #[sea_orm(column_name = "customCss", column_type = "JsonBinary")]
    pub custom_css: Option<Json>,
    /// [CustomCssStored] The one recoverable previous CSS revision, source included.
    #[sea_orm(column_name = "customCssPrevious", column_type = "JsonBinary")]
    pub custom_css_previous: Option<Json>,
    /// Favicon URL for link surveys (ENG-7667). The upgrade copies the organization's whitelabel favicon.
    #[sea_orm(column_name = "faviconUrl", column_type = "Text")]
    pub favicon_url: Option<String>,
    /// Link preview (Open Graph) image URL (ENG-7667). A survey's own preview image wins over it.
    #[sea_orm(column_name = "linkPreviewImageUrl", column_type = "Text")]
    pub link_preview_image_url: Option<String>,
    /// Where link surveys show the logo (ENG-7668). Upgraded kits keep today's position, top left.
    #[sea_orm(column_name = "logoPlacement", default_value = "topLeft")]
    pub logo_placement: BrandKitLogoPlacement,
    /// The kit's email style (ADR 0099), as `ZBrandKitEmailStyle` in apps/web: only the fields an owner set
    /// (logo, six colors, footer HTML). null or an absent field = follow the kit's survey style.
    #[sea_orm(column_type = "JsonBinary")]
    pub email: Option<Json>,
    /// All workspaces, or only the workspaces in `workspaces` (the `McpGrant` pattern).
    #[sea_orm(default_value = "all")]
    pub availability: BrandKitAvailability,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "BrandKit_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(has_many = "super::brand_kit_workspace::Entity")]
    Workspaces,
    #[sea_orm(has_many = "super::survey::Entity")]
    Surveys,
    #[sea_orm(has_many = "super::creative::Entity")]
    Creatives,
    #[sea_orm(has_many = "super::workspace::Entity")]
    DefaultForWorkspaces,
    #[sea_orm(has_many = "super::brand_kit_retained_file::Entity")]
    RetainedFiles,
    #[sea_orm(
        has_one = "super::organization::Entity",
        from = "Column::Id",
        to = "super::organization::Column::DefaultBrandKitId"
    )]
    DefaultForOrganization,
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::brand_kit_workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspaces.def()
    }
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Surveys.def()
    }
}

impl Related<super::creative::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Creatives.def()
    }
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DefaultForWorkspaces.def()
    }
}

impl Related<super::brand_kit_retained_file::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RetainedFiles.def()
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
