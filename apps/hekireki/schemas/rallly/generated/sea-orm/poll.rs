use super::poll_closed_reason::PollClosedReason;
use super::poll_kind::PollKind;
use super::poll_status::PollStatus;
use super::results_visibility::ResultsVisibility;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "polls")]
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
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub deadline: Option<DateTime>,
    #[sea_orm(column_type = "Text")]
    pub title: String,
    #[sea_orm(column_type = "Text")]
    pub description: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub location: Option<String>,
    /// What the organizer asked for: a provider to mint a link with at
    /// finalize ("zoom" | "meet" | "teams" | "webex"), or a link they pasted
    /// themselves.
    #[sea_orm(column_type = "JsonBinary")]
    pub conferencing: Option<Json>,
    #[sea_orm(column_type = "Text")]
    pub user_id: Option<String>,
    /// Unverified address a guest gave when creating the poll. Whoever logs in
    /// with it can add the poll to their account; never shown or emailed.
    #[sea_orm(column_type = "Text")]
    pub recovery_email: Option<String>,
    /// Zone the times were entered in. Null for date polls and legacy floating polls.
    #[sea_orm(column_type = "Text")]
    pub time_zone: Option<String>,
    /// set: every viewer starts in this zone; null: each viewer's own zone.
    #[sea_orm(column_type = "Text")]
    pub display_time_zone: Option<String>,
    /// Legacy time polls whose options are wall times stored as UTC; temporary,
    /// dropped once none remain.
    #[sea_orm(default_value = false)]
    pub floating: bool,
    #[sea_orm(default_value = "open")]
    pub status: PollStatus,
    pub closed_reason: Option<PollClosedReason>,
    #[sea_orm(default_value = "date")]
    pub kind: PollKind,
    #[sea_orm(default_value = false)]
    pub deleted: bool,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub deleted_at: Option<DateTime>,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub event_id: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub scheduled_event_id: Option<String>,
    #[sea_orm(default_value = false)]
    pub hide_participants: bool,
    /// Superseded by resultsVisibility and written alongside it until the code
    /// that reads only this column is gone. Always true unless results are
    /// always visible, so read the pair through getResultsVisibility.
    #[sea_orm(default_value = false)]
    pub hide_scores: bool,
    #[sea_orm(default_value = "always")]
    pub results_visibility: ResultsVisibility,
    #[sea_orm(default_value = true)]
    pub disable_comments: bool,
    #[sea_orm(default_value = false)]
    pub require_participant_email: bool,
    /// Whether participants may cast the tentative "if need be" vote. Positive
    /// flag so a future vote-type expansion adds columns rather than inverting a
    /// negative. Turning it off only blocks new tentative votes; existing ones
    /// are kept and stay visible.
    #[sea_orm(default_value = true)]
    pub allow_tentative_votes: bool,
    #[sea_orm(default_value = false)]
    pub muted: bool,
    #[sea_orm(column_type = "Text")]
    pub space_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "polls_user_id_fkey"
    )]
    User,
    #[sea_orm(
        belongs_to = "super::scheduled_event::Entity",
        from = "Column::ScheduledEventId",
        to = "super::scheduled_event::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "polls_scheduled_event_id_fkey"
    )]
    ScheduledEvent,
    #[sea_orm(
        belongs_to = "super::space::Entity",
        from = "Column::SpaceId",
        to = "super::space::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "polls_space_id_fkey"
    )]
    Space,
    #[sea_orm(has_many = "super::option::Entity")]
    Options,
    #[sea_orm(has_many = "super::participant::Entity")]
    Participants,
    #[sea_orm(has_many = "super::comment::Entity")]
    Comments,
    #[sea_orm(has_many = "super::vote::Entity")]
    Votes,
    #[sea_orm(has_many = "super::poll_invite::Entity")]
    Invites,
    #[sea_orm(has_many = "super::poll_activity::Entity")]
    Activities,
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
    }
}

impl Related<super::scheduled_event::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ScheduledEvent.def()
    }
}

impl Related<super::space::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Space.def()
    }
}

impl Related<super::option::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Options.def()
    }
}

impl Related<super::participant::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Participants.def()
    }
}

impl Related<super::comment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Comments.def()
    }
}

impl Related<super::vote::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Votes.def()
    }
}

impl Related<super::poll_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invites.def()
    }
}

impl Related<super::poll_activity::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Activities.def()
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
