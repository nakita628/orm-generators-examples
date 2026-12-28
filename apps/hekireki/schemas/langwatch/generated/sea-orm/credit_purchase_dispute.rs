use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One Stripe dispute on a credits purchase's payment (ADR-250 decision 18): each stamped once,
/// at our clock. The purchase pays for nothing while any of its disputes is open.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "CreditPurchaseDispute")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "creditPurchaseId", column_type = "Text")]
    pub credit_purchase_id: String,
    #[sea_orm(column_name = "stripePaymentIntentId", column_type = "Text")]
    pub stripe_payment_intent_id: String,
    /// Stripe's dispute id (dp_...).
    #[sea_orm(column_name = "stripeDisputeId", column_type = "Text")]
    pub stripe_dispute_id: String,
    /// When we recorded the chargeback, or the win when its opening was never seen.
    #[sea_orm(column_name = "disputedAt", column_type = "custom(\"timestamp(3)\")")]
    pub disputed_at: DateTime,
    /// When we recorded the win; null while the dispute stops the credit.
    #[sea_orm(column_name = "keptAt", column_type = "custom(\"timestamp(3)\")")]
    pub kept_at: Option<DateTime>,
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
