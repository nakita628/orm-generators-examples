use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

/// An admin asked for overseer access to the organization's personal projects (modules/organization/
/// specs/overseer-access-request.feature). One row per organization; it never turns access on.
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "OverseerAccessRequest")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "requestedByUserId", column_type = "Text")]
    pub requested_by_user_id: String,
    #[sea_orm(column_type = "Text")]
    pub reason: Option<String>,
    #[sea_orm(column_name = "requestedAt", column_type = "custom(\"timestamp(3)\")")]
    pub requested_at: DateTime,
    /// When LangWatch staff were told; null while they were not.
    #[sea_orm(
        column_name = "staffNotifiedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub staff_notified_at: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
