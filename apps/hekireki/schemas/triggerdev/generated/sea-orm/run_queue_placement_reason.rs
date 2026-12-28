use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "RunQueuePlacementReason"
)]
pub enum RunQueuePlacementReason {
    #[sea_orm(string_value = "ENV_PIN")]
    EnvPin,
    #[sea_orm(string_value = "ORG_PIN")]
    OrgPin,
    #[sea_orm(string_value = "REBALANCE")]
    Rebalance,
    #[sea_orm(string_value = "DEFAULT_RULE")]
    DefaultRule,
}
