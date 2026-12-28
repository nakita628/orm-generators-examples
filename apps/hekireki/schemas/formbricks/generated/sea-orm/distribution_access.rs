use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// Who may answer through a distribution's own link. Invite links answer either way (ADR 0116).
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "DistributionAccess")]
pub enum DistributionAccess {
    #[sea_orm(string_value = "anyone")]
    Anyone,
    #[sea_orm(string_value = "invite_only")]
    InviteOnly,
}
