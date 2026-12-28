use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// Where a `BookingAssetSource` row's units come from.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "BookingSourceKind")]
pub enum BookingSourceKind {
    #[sea_orm(string_value = "LOCATION")]
    Location,
    #[sea_orm(string_value = "UNPLACED")]
    Unplaced,
    #[sea_orm(string_value = "UNKNOWN")]
    Unknown,
    #[sea_orm(string_value = "UNASSIGNED")]
    Unassigned,
    #[sea_orm(string_value = "KIT")]
    Kit,
}
