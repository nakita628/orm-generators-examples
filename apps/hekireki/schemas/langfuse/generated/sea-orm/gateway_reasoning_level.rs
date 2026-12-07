use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "GatewayReasoningLevel"
)]
pub enum GatewayReasoningLevel {
    #[sea_orm(string_value = "MINIMAL")]
    Minimal,
    #[sea_orm(string_value = "LOW")]
    Low,
    #[sea_orm(string_value = "MEDIUM")]
    Medium,
    #[sea_orm(string_value = "HIGH")]
    High,
    #[sea_orm(string_value = "XHIGH")]
    Xhigh,
    #[sea_orm(string_value = "MAX")]
    Max,
}
