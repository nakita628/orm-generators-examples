use super::response_outcome::ResponseOutcome;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Stores a user's response to a survey, including their answers and metadata.
/// Each response is linked to a specific survey and optionally to a contact.
///
/// @property id - Unique identifier for the response
/// @property finished - Whether the survey was completed
/// @property survey - The associated survey
/// @property contact - The optional contact who provided the response
/// @property data - JSON object containing the actual response data
/// @property variables - Custom variables used in the response
/// @property ttc - Time to completion metrics
/// @property meta - Additional metadata about the response
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Response")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub updated_at: DateTime,
    #[sea_orm(default_value = false)]
    pub finished: bool,
    #[sea_orm(column_name = "surveyId", column_type = "Text")]
    pub survey_id: String,
    #[sea_orm(column_name = "contactId", column_type = "Text")]
    pub contact_id: Option<String>,
    #[sea_orm(column_name = "endingId", column_type = "Text")]
    pub ending_id: Option<String>,
    /// [ResponseData]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub data: Json,
    /// [ResponseVariables]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub variables: Json,
    /// [ResponseTtc]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub ttc: Json,
    /// [ResponseMeta]
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub meta: Json,
    /// Why a value in `data` will not read back as its declared Embedded Data type — a failed coercion
    /// or a truncated oversize value (ENG-1845). Server-computed on every ingest and never accepted
    /// from the client. Null means no ingest boundary has written it, which is not the same claim as
    /// an empty list: without this column a wrong-typed value is indistinguishable from an absent one,
    /// and surfacing that in the UI (v2) would have nothing to read.
    /// [ResponseIngestFlags]
    #[sea_orm(column_type = "JsonBinary")]
    pub ingest_flags: Option<Json>,
    /// What the Cal.com elements reported when the respondent booked, `{ [Question ID]: booking }`. `data`
    /// keeps the string "booked" for those questions, so this column is purely additive: it is omitted from
    /// every read without a `select` (`PRISMA_GLOBAL_OMIT`), and only the webhook body (as
    /// `calBookingsByQuestionId`) and `/api/v3/responses` read it. Server-derived from the incoming `data`,
    /// never accepted as a field of its own.
    /// [ResponseCalBookings]
    #[sea_orm(
        column_name = "cal_bookings_by_question_id",
        column_type = "JsonBinary"
    )]
    pub cal_bookings: Option<Json>,
    /// A reviewer's verdict on the response; null means none. `lowQuality` hides it from the Analysis
    /// export by default and from Feedback Records, and nothing else: it is never deleted and every
    /// count, list, webhook and integration still includes it (ENG-6780).
    pub outcome: Option<ResponseOutcome>,
    /// What the respondent was not shown (ENG-6936, ADR 0029): the blocks and elements a show-if kept
    /// from them, and per element its options, matrix rows and columns, by stable ids. Written by the
    /// survey while they answer; null means unknown (older responses and bundles), read as before.
    /// Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT), so it never reaches a v1/v2 payload,
    /// webhook or integration.
    /// [ResponseNotShown]
    #[sea_orm(column_type = "JsonBinary")]
    pub not_shown: Option<Json>,
    /// [ResponseContactAttributes]
    #[sea_orm(column_name = "contactAttributes", column_type = "JsonBinary")]
    pub contact_attributes: Option<Json>,
    #[sea_orm(column_name = "singleUseId", column_type = "Text")]
    pub single_use_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub language: Option<String>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "displayId", column_type = "Text")]
    pub display_id: Option<String>,
    /// The survey invite whose link created this response (ADR 0094). Set only by the server, never from
    /// API or browser input. Unique, so an invite is answered once; the response goes when its invite
    /// does. Omitted from reads without a `select` (PRISMA_GLOBAL_OMIT): no response payload carries it yet.
    /// Its unique index is built concurrently in a migration of its own.
    #[sea_orm(unique)]
    #[sea_orm(column_name = "inviteId", column_type = "Text")]
    pub invite_id: Option<String>,
    /// The distribution whose link the response came through (ADR 0113). Set by the server after it checks
    /// the distribution; null on app surveys, and on a link survey's responses from before the backfill,
    /// which count under its Survey link. `NoAction` blocks deleting a distribution that has responses,
    /// but, checked at the end of the statement, lets a survey or workspace delete remove both. Omitted
    /// from reads without a `select` (PRISMA_GLOBAL_OMIT). Its index is in ONLINE_INDEXES.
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
        fk_name = "Response_surveyId_fkey"
    )]
    Survey,
    #[sea_orm(
        belongs_to = "super::contact::Entity",
        from = "Column::ContactId",
        to = "super::contact::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Response_contactId_fkey"
    )]
    Contact,
    #[sea_orm(
        belongs_to = "super::display::Entity",
        from = "Column::DisplayId",
        to = "super::display::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "Response_displayId_fkey"
    )]
    Display,
    #[sea_orm(
        belongs_to = "super::survey_invite::Entity",
        from = "Column::InviteId",
        to = "super::survey_invite::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "Response_inviteId_fkey"
    )]
    Invite,
    #[sea_orm(
        belongs_to = "super::distribution::Entity",
        from = "Column::DistributionId",
        to = "super::distribution::Column::Id",
        on_update = "Cascade",
        on_delete = "NoAction",
        fk_name = "Response_distributionId_fkey"
    )]
    Distribution,
    #[sea_orm(has_many = "super::tags_on_responses::Entity")]
    Tags,
    #[sea_orm(has_many = "super::response_quota_link::Entity")]
    QuotaLinks,
    #[sea_orm(has_many = "super::workflow_run::Entity")]
    WorkflowRuns,
}

impl Related<super::survey::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Survey.def()
    }
}

impl Related<super::contact::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Contact.def()
    }
}

impl Related<super::display::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Display.def()
    }
}

impl Related<super::survey_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invite.def()
    }
}

impl Related<super::distribution::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Distribution.def()
    }
}

impl Related<super::tags_on_responses::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Tags.def()
    }
}

impl Related<super::response_quota_link::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::QuotaLinks.def()
    }
}

impl Related<super::workflow_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkflowRuns.def()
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
