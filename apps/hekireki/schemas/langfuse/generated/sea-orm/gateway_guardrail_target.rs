use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "GatewayGuardrailTarget"
)]
pub enum GatewayGuardrailTarget {
    #[sea_orm(string_value = "LAST_TURN")]
    LastTurn,
    #[sea_orm(string_value = "ENTIRE_INPUT")]
    EntireInput,
    #[sea_orm(string_value = "OUTPUT")]
    Output,
    #[sea_orm(string_value = "TOOL_CALL_ARGUMENTS")]
    ToolCallArguments,
    #[sea_orm(string_value = "TOOL_CALL_RESULTS")]
    ToolCallResults,
}
