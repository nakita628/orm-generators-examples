use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "GatewayMcpAuthType")]
pub enum GatewayMcpAuthType {
    #[sea_orm(string_value = "NONE")]
    None,
    #[sea_orm(string_value = "API_KEY_SHARED")]
    ApiKeyShared,
    #[sea_orm(string_value = "API_KEY_USER")]
    ApiKeyUser,
    #[sea_orm(string_value = "OAUTH_USER")]
    OauthUser,
    #[sea_orm(string_value = "OAUTH_CLIENT_CREDENTIALS")]
    OauthClientCredentials,
}
