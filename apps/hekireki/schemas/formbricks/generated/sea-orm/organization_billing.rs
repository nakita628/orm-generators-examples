use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// Stores billing and Stripe synchronization data for an organization.
///
/// @property organizationId - Reference to the organization
/// @property stripeCustomerId - Stripe customer ID for cloud billing
/// @property limits - Plan limits used by feature and quota checks
/// @property usageCycleAnchor - Stable anchor used to derive the current monthly usage cycle
/// @property stripe - Stripe synchronization snapshot data
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "OrganizationBilling")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub stripe_customer_id: Option<String>,
    /// [OrganizationBillingPlanLimits]
    #[sea_orm(column_type = "JsonBinary")]
    pub limits: Json,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub usage_cycle_anchor: Option<DateTime>,
    /// [OrganizationStripeBilling]
    #[sea_orm(column_type = "JsonBinary")]
    pub stripe: Option<Json>,
    #[sea_orm(
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "OrganizationBilling_organization_id_fkey"
    )]
    Organization,
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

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
