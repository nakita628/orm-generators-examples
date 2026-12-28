use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// How a booking slice's units are attributed to source locations.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "BookingSourceAllocation"
)]
pub enum BookingSourceAllocation {
    #[sea_orm(string_value = "LEGACY")]
    Legacy,
    #[sea_orm(string_value = "KIT")]
    Kit,
    #[sea_orm(string_value = "AUTO")]
    Auto,
    #[sea_orm(string_value = "MANUAL")]
    Manual,
}
