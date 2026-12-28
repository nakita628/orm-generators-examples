use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// One auto top-up charge (ADR-253); its id is the Stripe idempotency key of every call it makes.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "CreditAutoTopUpAttempt")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "agreementId", column_type = "Text")]
    pub agreement_id: String,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "amountUsdCents")]
    pub amount_usd_cents: i32,
    #[sea_orm(column_name = "chargedAmountMinor")]
    pub charged_amount_minor: i32,
    #[sea_orm(column_name = "chargedCurrency", column_type = "Text")]
    pub charged_currency: String,
    /// "claimed" (not yet sent), "charging", "paid", "needs_confirmation", "declined" or "voided".
    #[sea_orm(column_type = "Text", default_value = "charging")]
    pub status: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "stripeInvoiceId", column_type = "Text")]
    pub stripe_invoice_id: Option<String>,
    /// The invoice's page, where the cardholder confirms a payment the bank asked about.
    #[sea_orm(column_name = "confirmUrl", column_type = "Text")]
    pub confirm_url: Option<String>,
    #[sea_orm(column_name = "failureCode", column_type = "Text")]
    pub failure_code: Option<String>,
    #[sea_orm(column_name = "startedAt", column_type = "custom(\"timestamp(3)\")")]
    pub started_at: DateTime,
    #[sea_orm(column_name = "settledAt", column_type = "custom(\"timestamp(3)\")")]
    pub settled_at: Option<DateTime>,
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
