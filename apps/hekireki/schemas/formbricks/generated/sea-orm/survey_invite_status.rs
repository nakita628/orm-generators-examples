use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// A survey invite's stored status (ADR 0115). Expired is not stored: it is read from `expiresAt`.
#[derive(Debug, Clone, PartialEq, Eq, EnumIter, DeriveActiveEnum, Serialize, Deserialize)]
#[sea_orm(rs_type = "String", db_type = "Enum", enum_name = "SurveyInviteStatus")]
pub enum SurveyInviteStatus {
    #[sea_orm(string_value = "created")]
    Created,
    #[sea_orm(string_value = "opened")]
    Opened,
    #[sea_orm(string_value = "started")]
    Started,
    #[sea_orm(string_value = "completed")]
    Completed,
    #[sea_orm(string_value = "revoked")]
    Revoked,
}
