use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "GroupSource")]
pub enum GroupSource {
    #[sea_orm(string_value = "SCIM")]
    Scim,
    #[sea_orm(string_value = "MANUAL")]
    Manual,
}
