use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "LiteLLM_ResourceDiscoverySource")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    pub source_id: Uuid,
    #[sea_orm(column_type = "Text")]
    pub name: String,
    #[sea_orm(column_type = "Text")]
    pub credential_name: String,
    #[sea_orm(column_type = "Text")]
    pub scope: String,
    #[sea_orm(column_type = "Text")]
    pub provider: String,
    #[sea_orm(column_type = "Text")]
    pub resource_type: String,
    #[sea_orm(column_type = "Text")]
    pub account: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub project: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub region: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub project_number: Option<String>,
    #[sea_orm(default_value = "1")]
    pub revision: i64,
    #[sea_orm(default_value = "0")]
    pub inventory_revision: i64,
    pub interval_seconds: i32,
    #[sea_orm(default_value = 0)]
    pub crashes: i32,
    #[sea_orm(default_value = 0)]
    pub failures: i32,
    #[sea_orm(column_type = "Text", default_value = "active")]
    pub state: String,
    #[sea_orm(column_type = "TimestampWithTimeZone")]
    pub due: DateTimeWithTimeZone,
    #[sea_orm(column_type = "TimestampWithTimeZone")]
    pub retry_after: Option<DateTimeWithTimeZone>,
    pub scan_id: Option<Uuid>,
    #[sea_orm(column_type = "TimestampWithTimeZone")]
    pub expires: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_type = "TimestampWithTimeZone")]
    pub attempted: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_type = "TimestampWithTimeZone")]
    pub successful_finish: Option<DateTimeWithTimeZone>,
    #[sea_orm(column_type = "Text")]
    pub result: Option<String>,
    #[sea_orm(column_type = "Text")]
    pub error: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(has_many = "super::lite_llm_resource_discovery_inventory::Entity")]
    Inventory,
}

impl Related<super::lite_llm_resource_discovery_inventory::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Inventory.def()
    }
}

impl ActiveModelBehavior for ActiveModel {}
