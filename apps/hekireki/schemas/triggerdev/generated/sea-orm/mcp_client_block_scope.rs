use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "McpClientBlockScope"
)]
pub enum McpClientBlockScope {
    #[sea_orm(string_value = "CONNECTION")]
    Connection,
    #[sea_orm(string_value = "ORGANIZATION_CLIENT")]
    OrganizationClient,
}
