use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "RunQueuePlacementState"
)]
pub enum RunQueuePlacementState {
    #[sea_orm(string_value = "PLACING")]
    Placing,
    #[sea_orm(string_value = "STABLE")]
    Stable,
    #[sea_orm(string_value = "MOVING")]
    Moving,
    #[sea_orm(string_value = "RETIRED")]
    Retired,
}
