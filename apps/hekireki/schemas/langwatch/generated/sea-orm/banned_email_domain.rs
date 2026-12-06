use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// A sign-up email domain a platform operator banned (ADR-218): it and every subdomain are refused
/// at sign-up as a throwaway address. Platform-wide; owned by the organization module.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "BannedEmailDomain")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    /// Lowercase, no leading `@` or dot, at least two labels.
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub domain: String,
    #[sea_orm(column_type = "Text")]
    pub reason: Option<String>,
    /// The operator who banned it, or who approved the agent that did.
    #[sea_orm(column_name = "bannedById", column_type = "Text")]
    pub banned_by_id: String,
    /// `ops` (the Ops screen) or `agent` (an approved staff access session).
    #[sea_orm(column_type = "Text", default_value = "ops")]
    pub via: String,
    /// The staff access request an agent's ban ran under.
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
