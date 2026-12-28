use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One person's card in #new-signups (ADR-228): the state it is drawn from, each event's personal
/// details, and its Slack message. Found by its inbox; swept at 90 days. Erasure tombstones the
/// row (no address, details or state left); what stays in Slack follows ADR-228's own cleanup
/// rules, not this row's. Platform-wide. Owned by the organization module.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SignUpCard")]
pub struct Model {
    /// A random id, the card's aggregate id in the event log: nothing links it to a person once
    /// this row is erased.
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "cardKey", column_type = "Text")]
    pub card_key: String,
    /// The inbox the card is found by (`cardInboxOf`): every alias of one inbox shares it.
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub inbox: String,
    /// The first address seen for this inbox.
    #[sea_orm(column_type = "Text")]
    pub email: String,
    /// Each event's personal details (address, company and organisation names), by event key.
    #[sea_orm(column_type = "JsonBinary", default_value = "{}")]
    pub details: Json,
    /// The card lane's fold: verdict, chips, thread lines, applied keys, announcement. Null until then.
    #[sea_orm(column_type = "JsonBinary")]
    pub state: Option<Json>,
    /// The verdict word, beside the state, for the flood count and the digest.
    #[sea_orm(column_type = "Text")]
    pub verdict: Option<String>,
    /// null not shown yet, `held` for the flood digest, `digest`, or `card` shown.
    #[sea_orm(column_type = "Text")]
    pub announcement: Option<String>,
    /// Live card: every account linked to its inbox. Tombstone or account marker: the accounts it
    /// refuses (ADR-228 v4 bot review).
    #[sea_orm(
        column_name = "userIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub user_ids: Vec<String>,
    /// Event keys whose thread line Slack has.
    #[sea_orm(
        column_name = "postedLineKeys",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub posted_line_keys: Vec<String>,
    /// Line keys of an erased account scrubbed from a live card, for its lane to delete in Slack.
    #[sea_orm(
        column_name = "scrubbedLineKeys",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub scrubbed_line_keys: Vec<String>,
    /// Counts scrubs of an erased account: a lane's save from before one fails and is retried.
    #[sea_orm(default_value = 0)]
    pub scrubs: i32,
    /// The line being posted when a run stopped; looked up in the thread before it is posted again.
    #[sea_orm(column_name = "pendingLineKey", column_type = "Text")]
    pub pending_line_key: Option<String>,
    #[sea_orm(column_name = "slackChannel", column_type = "Text")]
    pub slack_channel: Option<String>,
    #[sea_orm(column_name = "slackTs", column_type = "Text")]
    pub slack_ts: Option<String>,
    /// Set when the person was erased: the row is a tombstone (no address, no details) that stops a
    /// late event recreating the card, until the 90-day sweep.
    #[sea_orm(column_name = "erasedAt", column_type = "custom(\"timestamp(3)\")")]
    pub erased_at: Option<DateTime>,
    /// When the card last turned shown or held; the flood counts refusals by it.
    #[sea_orm(column_name = "announcedAt", column_type = "custom(\"timestamp(3)\")")]
    pub announced_at: Option<DateTime>,
    /// Events whose send failed in their request, by event key: the digest run sends them again.
    #[sea_orm(column_type = "JsonBinary")]
    pub unsent: Option<Json>,
    /// On a tombstone: the message key and attempt time of a post whose id was never saved, so a
    /// retried lane can find that message and delete it.
    #[sea_orm(column_name = "erasedPost", column_type = "JsonBinary")]
    pub erased_post: Option<Json>,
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
pub enum Relation {}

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
