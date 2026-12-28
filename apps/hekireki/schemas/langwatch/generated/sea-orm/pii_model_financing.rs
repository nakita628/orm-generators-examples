use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// An organization whose PII redaction model LangWatch pays for, owned by data-privacy: when one
/// of its admins accepted paying instead, whether staff keep it free whatever its admins change,
/// and the last month operators heard its cap was reached.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PiiModelFinancing")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "endedAt", column_type = "custom(\"timestamp(3)\")")]
    pub ended_at: Option<DateTime>,
    #[sea_orm(column_name = "endedByUserId", column_type = "Text")]
    pub ended_by_user_id: Option<String>,
    #[sea_orm(column_name = "keptFree", default_value = false)]
    pub kept_free: bool,
    #[sea_orm(column_name = "capNoticedMonth", column_type = "Date")]
    pub cap_noticed_month: Option<Date>,
    /// Staff keep PII checks free up to this much a month at list price; null when not.
    #[sea_orm(column_name = "checksFreeMonthlyNanoUsd")]
    pub checks_free_monthly_nano_usd: Option<i64>,
    /// The monthly maximum staff set on PII checks; null for the default.
    #[sea_orm(column_name = "checksMaximumNanoUsd")]
    pub checks_maximum_nano_usd: Option<i64>,
    /// The last maximum notice sent for checks, kept as capNoticedMonth is.
    #[sea_orm(column_name = "checksNoticedMonth", column_type = "Date")]
    pub checks_noticed_month: Option<Date>,
    /// The maximum that notice named, and whether the checks were paid for; another has its own.
    #[sea_orm(column_name = "checksNoticedMaximumNanoUsd")]
    pub checks_noticed_maximum_nano_usd: Option<i64>,
    #[sea_orm(column_name = "checksNoticedCharged")]
    pub checks_noticed_charged: Option<bool>,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, _insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
