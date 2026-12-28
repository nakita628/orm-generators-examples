use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// PII redaction model usage per UTC day, organization, use ("trace_masking", "evaluator") and
/// outcome, owned by data-privacy: batches, texts, characters, model calls and held repeats.
/// The free columns sum its unpriced calls: billable characters, and what they cost LangWatch.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PiiRedactionDailyUsage")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Date")]
    pub day: Date,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub r#use: String,
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub outcome: String,
    #[sea_orm(default_value = 0)]
    pub batches: i32,
    #[sea_orm(default_value = "0")]
    pub texts: i64,
    #[sea_orm(default_value = "0")]
    pub characters: i64,
    #[sea_orm(default_value = "0")]
    pub calls: i64,
    #[sea_orm(column_name = "heldTexts", default_value = "0")]
    pub held_texts: i64,
    #[sea_orm(column_name = "heldCalls", default_value = "0")]
    pub held_calls: i64,
    #[sea_orm(column_name = "oversizedBatches", default_value = 0)]
    pub oversized_batches: i32,
    #[sea_orm(column_name = "freeCharacters", default_value = "0")]
    pub free_characters: i64,
    #[sea_orm(column_name = "freeCostNanoUsd", default_value = "0")]
    pub free_cost_nano_usd: i64,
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
