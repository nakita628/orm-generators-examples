use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// How a `BookingDispositionShare` row was made. Audit only.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(
    rs_type = "String",
    db_type = "Enum",
    enum_name = "DispositionShareOrigin"
)]
pub enum DispositionShareOrigin {
    #[sea_orm(string_value = "SEEDED")]
    Seeded,
    #[sea_orm(string_value = "RECORDED")]
    Recorded,
    #[sea_orm(string_value = "OVERFLOW")]
    Overflow,
}
