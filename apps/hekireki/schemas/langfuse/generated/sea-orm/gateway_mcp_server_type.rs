use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "GatewayMcpServerType"
)]
pub enum GatewayMcpServerType {
    #[sea_orm(string_value = "REMOTE")]
    Remote,
    #[sea_orm(string_value = "VIRTUAL")]
    Virtual,
}
