use super::survey_invite_source::SurveyInviteSource;
use super::survey_invite_status::SurveyInviteStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One entry to a link survey that is answered once (`GLOSSARY.md`, "Survey invite"; ADRs 0091, 0092).
/// Its link carries a random token and nothing else.
///
/// The `survey_invite_status` trigger writes `status` from the timestamps on every insert and update, in
/// the statement that changes them (ADR 0115), so no writer sets it, the previous release's pods included.
/// The same trigger gives an invite inserted without a distribution its survey's Survey link.
///
/// @property tokenHash - SHA-256 of the token, what an open finds the invite by
/// @property tokenEncrypted - the token encrypted with ENCRYPTION_KEY, so the same link can be returned again
/// @property embeddedData - the invite's Embedded Data, keyed by field name
/// @property externalReference - the caller's own ID for the occasion; at most one invite per survey
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SurveyInvite")]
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
    #[sea_orm(column_name = "surveyId", column_type = "Text")]
    pub survey_id: String,
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "tokenHash", column_type = "Text")]
    pub token_hash: String,
    #[sea_orm(column_name = "tokenEncrypted", column_type = "Text")]
    pub token_encrypted: String,
    /// [SurveyInviteEmbeddedData]
    #[sea_orm(
        column_name = "embeddedData",
        column_type = "JsonBinary",
        default_value = "{}"
    )]
    pub embedded_data: Json,
    #[sea_orm(column_name = "contactId", column_type = "Text")]
    pub contact_id: Option<String>,
    #[sea_orm(column_name = "externalReference", column_type = "Text")]
    pub external_reference: Option<String>,
    #[sea_orm(column_name = "expiresAt", column_type = "custom(\"timestamp(3)\")")]
    pub expires_at: Option<DateTime>,
    #[sea_orm(column_name = "openedAt", column_type = "custom(\"timestamp(3)\")")]
    pub opened_at: Option<DateTime>,
    #[sea_orm(column_name = "startedAt", column_type = "custom(\"timestamp(3)\")")]
    pub started_at: Option<DateTime>,
    #[sea_orm(column_name = "completedAt", column_type = "custom(\"timestamp(3)\")")]
    pub completed_at: Option<DateTime>,
    #[sea_orm(column_name = "revokedAt", column_type = "custom(\"timestamp(3)\")")]
    pub revoked_at: Option<DateTime>,
    #[sea_orm(default_value = "created")]
    pub status: SurveyInviteStatus,
    pub source: SurveyInviteSource,
    #[sea_orm(column_name = "workflowId", column_type = "Text")]
    pub workflow_id: Option<String>,
    #[sea_orm(column_name = "distributionId", column_type = "Text")]
    pub distribution_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::survey::Entity",
        from = "Column::SurveyId",
        to = "super::survey::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SurveyInvite_surveyId_fkey"
    )]
    Survey,
    #[sea_orm(
        belongs_to = "super::workspace::Entity",
        from = "Column::WorkspaceId",
        to = "super::workspace::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SurveyInvite_workspaceId_fkey"
    )]
    Workspace,
    #[sea_orm(
        belongs_to = "super::contact::Entity",
        from = "Column::ContactId",
        to = "super::contact::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SurveyInvite_contactId_fkey"
    )]
    Contact,
    #[sea_orm(
        belongs_to = "super::workflow::Entity",
        from = "Column::WorkflowId",
        to = "super::workflow::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "SurveyInvite_workflowId_fkey"
    )]
    Workflow,
    #[sea_orm(
        belongs_to = "super::distribution::Entity",
        from = "Column::DistributionId",
        to = "super::distribution::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "SurveyInvite_distributionId_fkey"
    )]
    Distribution,
    #[sea_orm(has_one = "super::response::Entity")]
    Response,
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

impl Related<super::contact::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Contact.def()
    }
}

impl Related<super::workflow::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Workflow.def()
    }
}

impl Related<super::distribution::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Distribution.def()
    }
}

impl Related<super::response::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Response.def()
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
