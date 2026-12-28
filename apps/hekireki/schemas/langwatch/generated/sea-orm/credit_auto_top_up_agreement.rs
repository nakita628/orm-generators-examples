use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// An organisation's agreement to auto top-up of prepaid credits (ADR-253), kept for good: a new
/// agreement ends the one before as replaced, and no row is deleted (Visa stored credentials).
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "CreditAutoTopUpAgreement")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    /// "on", "paused" (a top-up waits for the cardholder) or "ended".
    #[sea_orm(column_type = "Text", default_value = "on")]
    pub status: String,
    /// The credit each top-up adds, in US cents: the purchase's amount.
    #[sea_orm(column_name = "amountUsdCents")]
    pub amount_usd_cents: i32,
    /// What each top-up charges before tax, in the minor unit of `chargedCurrency`.
    #[sea_orm(column_name = "chargedAmountMinor")]
    pub charged_amount_minor: i32,
    #[sea_orm(column_name = "chargedCurrency", column_type = "Text")]
    pub charged_currency: String,
    #[sea_orm(column_name = "thresholdUsdCents")]
    pub threshold_usd_cents: i32,
    #[sea_orm(column_name = "monthlyLimitUsdCents")]
    pub monthly_limit_usd_cents: i32,
    #[sea_orm(column_name = "stripeCustomerId", column_type = "Text")]
    pub stripe_customer_id: String,
    /// The card saved at the checkout that turned it on.
    #[sea_orm(column_name = "stripePaymentMethodId", column_type = "Text")]
    pub stripe_payment_method_id: String,
    #[sea_orm(column_name = "cardBrand", column_type = "Text")]
    pub card_brand: String,
    #[sea_orm(column_name = "cardLast4", column_type = "Text")]
    pub card_last4: String,
    #[sea_orm(column_name = "termsVersion", column_type = "Text")]
    pub terms_version: String,
    /// The exact wording shown beside the box and above Pay.
    #[sea_orm(column_name = "termsText", column_type = "Text")]
    pub terms_text: String,
    #[sea_orm(column_name = "agreedByUserId", column_type = "Text")]
    pub agreed_by_user_id: Option<String>,
    #[sea_orm(column_name = "agreedAt", column_type = "custom(\"timestamp(3)\")")]
    pub agreed_at: DateTime,
    /// The paid checkout that turned it on: a replayed webhook finds this row.
    #[sea_orm(unique)]
    #[sea_orm(column_name = "stripeCheckoutSessionId", column_type = "Text")]
    pub stripe_checkout_session_id: String,
    /// The one top-up charging now, claimed by a conditional write.
    #[sea_orm(column_name = "inFlightAttemptId", column_type = "Text")]
    pub in_flight_attempt_id: Option<String>,
    #[sea_orm(column_name = "pausedAt", column_type = "custom(\"timestamp(3)\")")]
    pub paused_at: Option<DateTime>,
    /// The pause's "confirm this payment" email is still to be sent; the sweep sends it again.
    #[sea_orm(column_name = "confirmMailPending", default_value = false)]
    pub confirm_mail_pending: bool,
    /// The UTC month ("2026-12") the "monthly limit reached" email went out for.
    #[sea_orm(column_name = "limitNoticeMonth", column_type = "Text")]
    pub limit_notice_month: Option<String>,
    #[sea_orm(column_name = "endedAt", column_type = "custom(\"timestamp(3)\")")]
    pub ended_at: Option<DateTime>,
    /// "turned_off", "declined", "not_confirmed", "not_chargeable", "disputed", "refunded" or "replaced".
    #[sea_orm(column_name = "endReason", column_type = "Text")]
    pub end_reason: Option<String>,
    #[sea_orm(column_name = "endedByUserId", column_type = "Text")]
    pub ended_by_user_id: Option<String>,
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
