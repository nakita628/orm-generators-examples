use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "ContactDirectoryMatchingKey"
)]
pub enum ContactDirectoryMatchingKey {
    #[sea_orm(string_value = "email")]
    Email,
    #[sea_orm(string_value = "userId")]
    Userid,
}
