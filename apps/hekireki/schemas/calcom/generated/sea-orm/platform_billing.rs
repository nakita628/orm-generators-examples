use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PlatformBilling")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    pub id: i32,
    #[sea_orm(column_name = "customerId", column_type = "Text")]
    pub customer_id: String,
    #[sea_orm(column_name = "subscriptionId", column_type = "Text")]
    pub subscription_id: Option<String>,
    #[sea_orm(column_name = "priceId", column_type = "Text")]
    pub price_id: Option<String>,
    #[sea_orm(column_type = "Text", default_value = "none")]
    pub plan: String,
    #[sea_orm(column_name = "billingCycleStart")]
    pub billing_cycle_start: Option<i32>,
    #[sea_orm(column_name = "billingCycleEnd")]
    pub billing_cycle_end: Option<i32>,
    #[sea_orm(default_value = false)]
    pub overdue: Option<bool>,
    #[sea_orm(column_name = "managerBillingId")]
    pub manager_billing_id: Option<i32>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::platform_billing::Entity",
        from = "Column::ManagerBillingId",
        to = "super::platform_billing::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "PlatformBilling_managerBillingId_fkey"
    )]
    ManagerBilling,
    #[sea_orm(
        belongs_to = "super::team::Entity",
        from = "Column::Id",
        to = "super::team::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "PlatformBilling_id_fkey"
    )]
    Team,
    #[sea_orm(
        has_many = "super::platform_billing::Entity",
        from = "Column::Id",
        to = "super::platform_billing::Column::ManagerBillingId"
    )]
    ManagedBillings,
}

impl Related<super::platform_billing::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ManagerBilling.def()
    }
}

impl Related<super::team::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Team.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
