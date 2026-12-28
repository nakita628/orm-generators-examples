use super::distribution_access::DistributionAccess;
use super::distribution_status::DistributionStatus;
use super::distribution_type::DistributionType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One way a link survey is shared, with its own link (`/s/{id}`, ADR 0114), settings and numbers.
///
/// Every link survey has exactly one Survey link (`isSurveyLink`), which keeps the address `/s/{surveyId}`
/// and can't be archived or deleted. The `distribution_survey_link` trigger on "Survey" creates it when a
/// link survey is inserted or switched to link, and copies the survey's link settings onto it whenever they
/// change, so every writer (the app, seeds, the previous release's pods) keeps it in step. At most one per
/// survey is enforced by the partial unique index "Distribution_surveyId_survey_link_key" (migration only:
/// `@@unique` has no `where`).
///
/// @property access - "Only people with an invite" replaces the survey's `singleUse.enabled`
/// @property pin - stored as the survey's was: four digits, plain text, never sent to the browser
/// @property slug - the pretty URL, unique instance-wide
/// @property config - type-specific settings
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Distribution")]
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
    pub r#type: DistributionType,
    #[sea_orm(default_value = "draft")]
    pub status: DistributionStatus,
    #[sea_orm(column_name = "isSurveyLink", default_value = false)]
    pub is_survey_link: bool,
    #[sea_orm(column_name = "surveyId", column_type = "Text")]
    pub survey_id: String,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(default_value = "anyone")]
    pub access: DistributionAccess,
    #[sea_orm(column_type = "Text")]
    pub pin: Option<String>,
    #[sea_orm(column_name = "isVerifyEmailEnabled", default_value = false)]
    pub is_verify_email_enabled: bool,
    /// [SurveyRecaptcha]
    #[sea_orm(
        column_type = "JsonBinary",
        default_value = "{\"enabled\": false, \"threshold\":0.1}"
    )]
    pub recaptcha: Option<Json>,
    /// [SurveyLinkMetadata]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub metadata: Json,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub slug: Option<String>,
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub config: Json,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::survey::Entity",
        from = "(Column::SurveyId, Column::WorkspaceId)",
        to = "(super::survey::Column::Id, super::survey::Column::WorkspaceId)",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Distribution_surveyId_workspaceId_fkey"
    )]
    Survey,
    #[sea_orm(
        belongs_to = "super::workspace::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspace::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Distribution_workspaceId_fkey"
    )]
    Workspace,
    #[sea_orm(has_many = "super::response::Entity")]
    Responses,
    #[sea_orm(has_many = "super::display::Entity")]
    Displays,
    #[sea_orm(has_many = "super::survey_invite::Entity")]
    Invites,
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Survey.def()
    }
}

impl Related<super::workspace::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workspace.def()
    }
}

impl Related<super::response::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Responses.def()
    }
}

impl Related<super::display::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Displays.def()
    }
}

impl Related<super::survey_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invites.def()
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
