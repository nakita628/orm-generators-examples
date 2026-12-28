use super::survey_overlay::SurveyOverlay;
use super::widget_placement::WidgetPlacement;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Main grouping mechanism for resources in Formbricks.
/// Each organization can have multiple workspaces to separate different applications or products.
///
/// @property id - Unique identifier for the workspace
/// @property name - Display name of the workspace
/// @property organization - Reference to parent organization
/// @property surveys - Collection of surveys in this workspace
/// @property styling - Workspace-wide styling configuration
/// @property config - Workspace-specific configuration
/// @property recontactDays - Default recontact delay for surveys
/// @property placement - Default widget placement for in-app surveys
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Workspace")]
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
    #[sea_orm(unique)]
    #[sea_orm(column_name = "legacyEnvironmentId", column_type = "Text")]
    pub legacy_environment_id: Option<String>,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    /// The insert trigger supplies the organization's default for old and new writers.
    #[sea_orm(column_name = "knowledgeGraphId", column_type = "Text")]
    pub knowledge_graph_id: String,
    /// [WorkspaceConfig]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub config: Json,
    #[sea_orm(column_name = "recontactDays", default_value = 7)]
    pub recontact_days: i32,
    #[sea_orm(default_value = "bottomRight")]
    pub placement: WidgetPlacement,
    #[sea_orm(column_name = "clickOutsideClose", default_value = true)]
    pub click_outside_close: bool,
    #[sea_orm(default_value = "none")]
    pub overlay: SurveyOverlay,
    /// Custom overlay colour (hex, no alpha) and opacity (10-100%). null = the preset for `overlay`.
    #[sea_orm(column_name = "overlayColor", column_type = "Text")]
    pub overlay_color: Option<String>,
    #[sea_orm(column_name = "overlayOpacity")]
    pub overlay_opacity: Option<i32>,
    #[sea_orm(column_name = "appSetupCompleted", default_value = false)]
    pub app_setup_completed: bool,
    #[sea_orm(column_name = "customHeadScripts", column_type = "Text")]
    pub custom_head_scripts: Option<String>,
    #[sea_orm(column_name = "contactDirectoryId", column_type = "Text")]
    pub contact_directory_id: Option<String>,
    #[sea_orm(column_name = "defaultBrandKitId", column_type = "Text")]
    pub default_brand_kit_id: String,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Workspace_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(
        belongs_to = "super::knowledge_graph::Entity",
        from = "(Column::KnowledgeGraphId, Column::OrganizationId)",
        to = "(super::knowledge_graph::Column::Id, super::knowledge_graph::Column::OrganizationId)",
        on_update = "Cascade",
        on_delete = "NoAction",
        fk_name = "Workspace_knowledgeGraphId_organizationId_fkey"
    )]
    KnowledgeGraph,
    #[sea_orm(
        belongs_to = "super::contact_directory::Entity",
        from = "Column::ContactDirectoryId",
        to = "super::contact_directory::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "Workspace_contactDirectoryId_fkey"
    )]
    ContactDirectory,
    #[sea_orm(
        belongs_to = "super::brand_kit::Entity",
        from = "Column::DefaultBrandKitId",
        to = "super::brand_kit::Column::Id",
        on_update = "Cascade",
        on_delete = "NoAction",
        fk_name = "Workspace_defaultBrandKitId_fkey"
    )]
    DefaultBrandKit,
    #[sea_orm(has_many = "super::language::Entity")]
    Languages,
    #[sea_orm(has_many = "super::embedded_data::Entity")]
    EmbeddedData,
    #[sea_orm(has_many = "super::workspace_team::Entity")]
    WorkspaceTeams,
    #[sea_orm(has_many = "super::feedback_directory_workspace::Entity")]
    FeedbackDirectoryWorkspaces,
    #[sea_orm(has_many = "super::chart::Entity")]
    Charts,
    #[sea_orm(has_many = "super::dashboard::Entity")]
    Dashboards,
    #[sea_orm(has_many = "super::embedded_field_label::Entity")]
    EmbeddedFieldLabels,
    #[sea_orm(has_many = "super::creative::Entity")]
    Creatives,
    #[sea_orm(has_many = "super::distribution::Entity")]
    Distributions,
    #[sea_orm(has_many = "super::attachment_export::Entity")]
    AttachmentExports,
    #[sea_orm(has_many = "super::brand_kit_workspace::Entity")]
    BrandKits,
    #[sea_orm(has_many = "super::survey::Entity")]
    Surveys,
    #[sea_orm(has_many = "super::contact::Entity")]
    Contacts,
    #[sea_orm(has_many = "super::action_class::Entity")]
    ActionClasses,
    #[sea_orm(has_many = "super::contact_attribute_key::Entity")]
    ContactAttributeKeys,
    #[sea_orm(has_many = "super::webhook::Entity")]
    Webhooks,
    #[sea_orm(has_many = "super::tag::Entity")]
    Tags,
    #[sea_orm(has_many = "super::segment::Entity")]
    Segments,
    #[sea_orm(has_many = "super::integration::Entity")]
    Integrations,
    #[sea_orm(has_many = "super::api_key_workspace::Entity")]
    ApiKeyWorkspaces,
    #[sea_orm(has_many = "super::feedback_source::Entity")]
    FeedbackSources,
    #[sea_orm(has_many = "super::workflow::Entity")]
    Workflows,
    #[sea_orm(has_many = "super::survey_invite::Entity")]
    SurveyInvites,
    #[sea_orm(has_many = "super::workflow_run::Entity")]
    WorkflowRuns,
    #[sea_orm(has_many = "super::workflow_schedule::Entity")]
    WorkflowSchedules,
    #[sea_orm(has_many = "super::mcp_grant_workspace::Entity")]
    McpGrants,
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::knowledge_graph::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::KnowledgeGraph.def()
    }
}

impl Related<super::contact_directory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ContactDirectory.def()
    }
}

impl Related<super::brand_kit::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::DefaultBrandKit.def()
    }
}

impl Related<super::language::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Languages.def()
    }
}

impl Related<super::embedded_data::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EmbeddedData.def()
    }
}

impl Related<super::workspace_team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkspaceTeams.def()
    }
}

impl Related<super::feedback_directory_workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackDirectoryWorkspaces.def()
    }
}

impl Related<super::chart::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Charts.def()
    }
}

impl Related<super::dashboard::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Dashboards.def()
    }
}

impl Related<super::embedded_field_label::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EmbeddedFieldLabels.def()
    }
}

impl Related<super::creative::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Creatives.def()
    }
}

impl Related<super::distribution::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Distributions.def()
    }
}

impl Related<super::attachment_export::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::AttachmentExports.def()
    }
}

impl Related<super::brand_kit_workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BrandKits.def()
    }
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Surveys.def()
    }
}

impl Related<super::contact::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Contacts.def()
    }
}

impl Related<super::action_class::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ActionClasses.def()
    }
}

impl Related<super::contact_attribute_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ContactAttributeKeys.def()
    }
}

impl Related<super::webhook::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Webhooks.def()
    }
}

impl Related<super::tag::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Tags.def()
    }
}

impl Related<super::segment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Segments.def()
    }
}

impl Related<super::integration::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Integrations.def()
    }
}

impl Related<super::api_key_workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ApiKeyWorkspaces.def()
    }
}

impl Related<super::feedback_source::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::FeedbackSources.def()
    }
}

impl Related<super::workflow::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workflows.def()
    }
}

impl Related<super::survey_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SurveyInvites.def()
    }
}

impl Related<super::workflow_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkflowRuns.def()
    }
}

impl Related<super::workflow_schedule::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkflowSchedules.def()
    }
}

impl Related<super::mcp_grant_workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::McpGrants.def()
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
