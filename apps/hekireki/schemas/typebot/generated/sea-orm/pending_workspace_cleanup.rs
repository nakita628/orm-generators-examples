use sea_orm::entity::prelude::*;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "PendingWorkspaceCleanup")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_name = "workspaceId", column_type = "Text")]
    pub workspace_id: String,
    #[sea_orm(column_name = "requestedById", column_type = "Text")]
    pub requested_by_id: Option<String>,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "claimableCustomPlanId", column_type = "Text")]
    pub claimable_custom_plan_id: Option<String>,
    #[sea_orm(
        column_name = "checkoutExpiresAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub checkout_expires_at: DateTime,
    #[sea_orm(column_name = "stripeIds", column_type = "JsonBinary")]
    pub stripe_ids: Json,
    #[sea_orm(column_name = "stripeIdToRecheck", column_type = "Text")]
    pub stripe_id_to_recheck: Option<String>,
    #[sea_orm(
        column_name = "stripeRecheckAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub stripe_recheck_at: Option<DateTime>,
    #[sea_orm(column_name = "hasFilesToDelete")]
    pub has_files_to_delete: bool,
    #[sea_orm(column_name = "workflowId", column_type = "Text")]
    pub workflow_id: Option<String>,
    #[sea_orm(column_name = "claimedUntil", column_type = "custom(\"timestamp(3)\")")]
    pub claimed_until: Option<DateTime>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {}

impl ActiveModelBehavior for ActiveModel {}
