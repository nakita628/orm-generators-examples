use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One sign-up screening's personal details and verdict (ADR-223), by the screening id the
/// SignUpScreened fact carries; the fact holds ids and enums only. Platform-wide: written before
/// any tenant exists. Owned by the organization module.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SignUpAttempt")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "screeningId", column_type = "Text")]
    pub screening_id: String,
    /// Trimmed and lowercased.
    #[sea_orm(column_type = "Text")]
    pub email: String,
    #[sea_orm(column_type = "Text")]
    pub name: Option<String>,
    /// `social`, `passkey`, `email`, `existing` or `company`.
    #[sea_orm(column_type = "Text")]
    pub door: String,
    /// `allow`, `refuse` or `unsure`: what the screening decided, refused or not.
    #[sea_orm(column_type = "Text")]
    pub decision: String,
    /// `let_in`, `hard_rule`, `series`, `score` or `model`.
    #[sea_orm(column_name = "decidedBy", column_type = "Text")]
    pub decided_by: String,
    #[sea_orm(
        column_name = "signalIds",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub signal_ids: Vec<String>,
    #[sea_orm(column_name = "underReview", default_value = false)]
    pub under_review: bool,
    /// The account the door wrote after this screening; null until it is written.
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: Option<String>,
    /// How #new-signups heard of it: `card`, `held` for the flood digest, or `digest`; null until then.
    #[sea_orm(column_type = "Text")]
    pub announcement: Option<String>,
    /// How staff settled it: `accepted` or `switched_off`; null while open.
    #[sea_orm(column_type = "Text")]
    pub review: Option<String>,
    /// The company created or renamed, on the `company` door only (ADR-223 decision 8).
    #[sea_orm(column_name = "companyName", column_type = "Text")]
    pub company_name: Option<String>,
    /// The company name folded with each run of digits read as `#`: what a series check matches on.
    #[sea_orm(column_name = "companySeriesKey", column_type = "Text")]
    pub company_series_key: Option<String>,
    /// The company name folded the same way, digits kept: the same name is no look-alike of itself.
    #[sea_orm(column_name = "companyFoldedName", column_type = "Text")]
    pub company_folded_name: Option<String>,
    /// `allow`, `refuse` or `unsure`: the other layers' verdict where an enforcing decision model gave
    /// none, which the runner gate reads; null otherwise (ADR-223).
    #[sea_orm(column_name = "runnerDecision", column_type = "Text")]
    pub runner_decision: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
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
        Ok(self)
    }
}
