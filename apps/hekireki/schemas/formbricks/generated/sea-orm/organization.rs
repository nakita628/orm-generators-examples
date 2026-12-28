use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Represents the top-level organizational hierarchy in Formbricks.
/// Self-hosting instances typically have a single organization, while Formbricks Cloud
/// supports multiple organizations with multi-tenancy.
///
/// @property id - Unique identifier for the organization
/// @property name - Display name of the organization
/// @property memberships - User memberships within the organization
/// @property workspaces - Collection of workspaces owned by the organization
/// @property billing - JSON field containing billing information
/// @property whitelabel - Whitelabel configuration for the organization
/// @property isAISmartToolsEnabled - Controls access to AI smart tools (e.g. translations) that never touch collected data
/// @property displayTimeZone - Optional IANA time zone used for human-facing response timestamps (exports, integrations) and for the calendar days behind the analytics date filters (survey summary, charts, dashboards); null means UTC
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Organization")]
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
    /// [OrganizationWhitelabel]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub whitelabel: Json,
    #[sea_orm(column_name = "isAISmartToolsEnabled", default_value = false)]
    pub is_aismart_tools_enabled: bool,
    #[sea_orm(column_name = "displayTimeZone", column_type = "Text")]
    pub display_time_zone: Option<String>,
    /// Whether link and in-app surveys show the "Powered by Formbricks" badge. Hiding it needs the
    /// remove-branding licence. Replaces the workspace columns of the same name, kept for one release.
    #[sea_orm(column_name = "linkSurveyBranding", default_value = true)]
    pub link_survey_branding: bool,
    #[sea_orm(column_name = "inAppSurveyBranding", default_value = true)]
    pub in_app_survey_branding: bool,
    /// Respondent email branding; hiding it requires the remove-branding licence (ADR 0098).
    #[sea_orm(column_name = "emailBranding", default_value = true)]
    pub email_branding: bool,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "defaultBrandKitId", column_type = "Text")]
    pub default_brand_kit_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::brand_kit::Entity",
        from = "Column::DefaultBrandKitId",
        to = "super::brand_kit::Column::Id",
        on_update = "Cascade",
        on_delete = "NoAction",
        fk_name = "Organization_defaultBrandKitId_fkey"
    )]
    DefaultBrandKit,
    #[sea_orm(has_many = "super::membership::Entity")]
    Memberships,
    #[sea_orm(has_many = "super::workspace::Entity")]
    Workspaces,
    #[sea_orm(has_many = "super::organization_setup_checkout::Entity")]
    SetupCheckouts,
    #[sea_orm(has_many = "super::invite::Entity")]
    Invites,
    #[sea_orm(has_many = "super::team::Entity")]
    Teams,
    #[sea_orm(has_many = "super::api_key::Entity")]
    ApiKeys,
    #[sea_orm(has_many = "super::feedback_directory::Entity")]
    FeedbackDirectories,
    #[sea_orm(has_many = "super::knowledge_graph::Entity")]
    KnowledgeGraphs,
    #[sea_orm(has_many = "super::contact_directory::Entity")]
    ContactDirectories,
    #[sea_orm(has_many = "super::retention_policy::Entity")]
    RetentionPolicies,
    #[sea_orm(has_many = "super::retention_exemption::Entity")]
    RetentionExemptions,
    #[sea_orm(has_many = "super::retention_run::Entity")]
    RetentionRuns,
    #[sea_orm(has_many = "super::retention_notice::Entity")]
    RetentionNotices,
    #[sea_orm(has_many = "super::mcp_grant_organization::Entity")]
    McpGrants,
    #[sea_orm(has_many = "super::member_attribute_key::Entity")]
    MemberAttributeKeys,
    #[sea_orm(
        has_many = "super::brand_kit::Entity",
        from = "Column::Id",
        to = "super::brand_kit::Column::OrganizationId"
    )]
    BrandKits,
    #[sea_orm(has_one = "super::organization_billing::Entity")]
    Billing,
}

impl Related<super::brand_kit::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DefaultBrandKit.def()
    }
}

impl Related<super::membership::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Memberships.def()
    }
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspaces.def()
    }
}

impl Related<super::organization_setup_checkout::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SetupCheckouts.def()
    }
}

impl Related<super::invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invites.def()
    }
}

impl Related<super::team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Teams.def()
    }
}

impl Related<super::api_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ApiKeys.def()
    }
}

impl Related<super::feedback_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackDirectories.def()
    }
}

impl Related<super::knowledge_graph::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::KnowledgeGraphs.def()
    }
}

impl Related<super::contact_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ContactDirectories.def()
    }
}

impl Related<super::retention_policy::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RetentionPolicies.def()
    }
}

impl Related<super::retention_exemption::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RetentionExemptions.def()
    }
}

impl Related<super::retention_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RetentionRuns.def()
    }
}

impl Related<super::retention_notice::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RetentionNotices.def()
    }
}

impl Related<super::mcp_grant_organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::McpGrants.def()
    }
}

impl Related<super::member_attribute_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::MemberAttributeKeys.def()
    }
}

impl Related<super::organization_billing::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Billing.def()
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
