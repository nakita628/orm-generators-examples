use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "GatewayPolicyType")]
pub enum GatewayPolicyType {
    #[sea_orm(string_value = "MODEL_ACCESS")]
    ModelAccess,
    #[sea_orm(string_value = "MODEL_RATE_LIMIT")]
    ModelRateLimit,
    #[sea_orm(string_value = "MCP_ACCESS")]
    McpAccess,
}
