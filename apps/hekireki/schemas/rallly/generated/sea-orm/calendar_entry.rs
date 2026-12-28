use super::calendar_entry_status::CalendarEntryStatus;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The copy of an event in its host's own calendar. The calendar provider
/// invites the guests from it.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "calendar_entries")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub scheduled_event_id: String,
    /// Whose calendar it is in: the poll owner at booking, not whoever booked
    #[sea_orm(column_type = "Text")]
    pub user_id: String,
    #[sea_orm(column_type = "Text")]
    pub provider: String,
    /// The account rather than the connection, so an account that is disconnected and connected again can still remove the event
    #[sea_orm(column_type = "Text")]
    pub provider_account_id: String,
    #[sea_orm(column_type = "Text")]
    pub provider_calendar_id: String,
    /// Chosen by Rallly before the request, so a repeated create cannot make a second event
    #[sea_orm(column_type = "Text")]
    pub provider_event_id: String,
    /// Anchors a floating time, fixed at booking so the event matches the meeting
    #[sea_orm(column_type = "Text")]
    pub time_zone: Option<String>,
    /// Where the host opens it. Set once the provider confirmed the event
    #[sea_orm(column_type = "Text")]
    pub url: Option<String>,
    #[sea_orm(default_value = "pending")]
    pub status: CalendarEntryStatus,
    /// Why it could not be created. Set means the guests got Rallly's invites
    #[sea_orm(column_type = "Text")]
    pub failure_reason: Option<String>,
    /// Whether the provider tells the guests when the event is removed
    #[sea_orm(default_value = true)]
    pub notify_guests: bool,
    /// Tries at removing it
    #[sea_orm(default_value = 0)]
    pub attempts: i32,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub next_attempt_at: Option<DateTime>,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub claimed_at: Option<DateTime>,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::scheduled_event::Entity",
        from = "Column::ScheduledEventId",
        to = "super::scheduled_event::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "calendar_entries_scheduled_event_id_fkey"
    )]
    ScheduledEvent,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::UserId",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "calendar_entries_user_id_fkey"
    )]
    User,
}

impl Related<super::scheduled_event::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ScheduledEvent.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::User.def()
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
