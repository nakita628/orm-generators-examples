use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One prepaid credits purchase (ADR-250): a one-off Stripe Checkout payment, spent first on
/// billable Strict PII checks for 12 months. Billing owns it. Amounts are whole US cents.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "CreditPurchase")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    /// The credit bought, in US cents, whatever currency the card was charged in.
    #[sea_orm(column_name = "amountUsdCents")]
    pub amount_usd_cents: i32,
    /// What the card was charged before VAT, in the minor unit of `chargedCurrency` (the same number in EUR as in USD).
    #[sea_orm(column_name = "chargedAmountMinor")]
    pub charged_amount_minor: i32,
    /// "USD" or "EUR".
    #[sea_orm(column_name = "chargedCurrency", column_type = "Text")]
    pub charged_currency: String,
    /// One purchase per paid checkout: a replayed webhook finds this row.
    #[sea_orm(unique)]
    #[sea_orm(column_name = "stripeCheckoutSessionId", column_type = "Text")]
    pub stripe_checkout_session_id: String,
    #[sea_orm(column_name = "stripePaymentIntentId", column_type = "Text")]
    pub stripe_payment_intent_id: Option<String>,
    #[sea_orm(column_name = "stripeInvoiceId", column_type = "Text")]
    pub stripe_invoice_id: Option<String>,
    #[sea_orm(column_name = "purchasedByUserId", column_type = "Text")]
    pub purchased_by_user_id: Option<String>,
    /// When our webhook recorded the paid checkout, never Stripe's event time.
    #[sea_orm(column_name = "purchasedAt", column_type = "custom(\"timestamp(3)\")")]
    pub purchased_at: DateTime,
    /// purchasedAt plus 12 calendar months.
    #[sea_orm(column_name = "expiresAt", column_type = "custom(\"timestamp(3)\")")]
    pub expires_at: DateTime,
    /// "paid", "disputed", "kept" (a dispute we won) or "refunded_by_stripe".
    #[sea_orm(column_type = "Text", default_value = "paid")]
    pub state: String,
    #[sea_orm(column_name = "disputedAt", column_type = "custom(\"timestamp(3)\")")]
    pub disputed_at: Option<DateTime>,
    #[sea_orm(column_name = "keptAt", column_type = "custom(\"timestamp(3)\")")]
    pub kept_at: Option<DateTime>,
    #[sea_orm(column_name = "refundedAt", column_type = "custom(\"timestamp(3)\")")]
    pub refunded_at: Option<DateTime>,
    /// When "Your credits ran out" went out for this, the newest purchase.
    #[sea_orm(
        column_name = "depletionNoticeSentAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub depletion_notice_sent_at: Option<DateTime>,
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
