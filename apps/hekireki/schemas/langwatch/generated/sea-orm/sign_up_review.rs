use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Whether one account waits on sign-up review (ADR-223 decision 3): held from the doors that
/// spend, mint a credential or send to a URL until accepted. Ids only, so it outlives the attempt
/// sweep; deleted when the account is erased. Platform-wide. Owned by the organization module.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "SignUpReview")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "userId", column_type = "Text")]
    pub user_id: String,
    /// The screening that decided it: at sign-up, or at the account's first gated door.
    #[sea_orm(column_name = "screeningId", column_type = "Text")]
    pub screening_id: String,
    /// That screening's verdict: allow, unsure or refuse.
    #[sea_orm(column_type = "Text")]
    pub decision: String,
    #[sea_orm(column_name = "underReview")]
    pub under_review: bool,
    /// When an operator or an agent accepted it; null while it waits or when it never waited.
    #[sea_orm(column_name = "settledAt", column_type = "custom(\"timestamp(3)\")")]
    pub settled_at: Option<DateTime>,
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
