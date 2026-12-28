use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// When participants can see how many votes each option has.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "results_visibility")]
pub enum ResultsVisibility {
    #[sea_orm(string_value = "always")]
    Always,
    #[sea_orm(string_value = "afterResponse")]
    Afterresponse,
    #[sea_orm(string_value = "never")]
    Never,
}
