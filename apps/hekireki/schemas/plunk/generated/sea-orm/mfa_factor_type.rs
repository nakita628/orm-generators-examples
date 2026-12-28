use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "MfaFactorType")]
pub enum MfaFactorType {
    #[sea_orm(string_value = "TOTP")]
    Totp,
    #[sea_orm(string_value = "PASSKEY")]
    Passkey,
}
