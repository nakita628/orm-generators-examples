use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// draft → active (publish); active ⇄ paused; active or paused → archived; archived → paused (unarchive).
/// A draft is deleted, not archived.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "DistributionStatus")]
pub enum DistributionStatus {
    #[sea_orm(string_value = "draft")]
    Draft,
    #[sea_orm(string_value = "active")]
    Active,
    #[sea_orm(string_value = "paused")]
    Paused,
    #[sea_orm(string_value = "archived")]
    Archived,
}
