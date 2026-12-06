use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The email domains that allow plus-addressed sign-ups (ADR-221); organization owns it.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PlusAddressDomain")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    /// Lowercase ASCII, no leading `@` or dot, at least two labels.
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub domain: String,
    #[sea_orm(column_type = "Text")]
    pub reason: Option<String>,
    /// The operator who allowed it, or who approved the agent that did; null for the seed.
    #[sea_orm(column_name = "allowedById", column_type = "Text")]
    pub allowed_by_id: Option<String>,
    /// `ops` (the Ops screen), `agent` (an approved staff access session) or `seed` (migration).
    #[sea_orm(column_type = "Text", default_value = "ops")]
    pub via: String,
    /// The staff access request an agent's change ran under.
    #[sea_orm(column_name = "staffAccessRequestId", column_type = "Text")]
    pub staff_access_request_id: Option<String>,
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
