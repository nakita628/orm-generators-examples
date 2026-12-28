use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "GatewayMcpCapability"
)]
pub enum GatewayMcpCapability {
    #[sea_orm(string_value = "TOOLS")]
    Tools,
    #[sea_orm(string_value = "PROMPTS")]
    Prompts,
    #[sea_orm(string_value = "RESOURCES")]
    Resources,
}
