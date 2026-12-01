use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

/// The image of a machine from defineMachine() that a deployment built, and its microVM template
#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "WorkerDeploymentMachine")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "deploymentId", column_type = "Text")]
    pub deployment_id: String,
    /// The id given to defineMachine(), e.g. "coding-box"
    #[sea_orm(column_name = "machineId", column_type = "Text")]
    pub machine_id: String,
    /// Pinned by digest
    #[sea_orm(column_name = "imageReference", column_type = "Text")]
    pub image_reference: String,
    /// Key of the microVM template prebuilt from this image, set when the builder succeeds
    #[sea_orm(column_name = "templateKey", column_type = "Text")]
    pub template_key: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::worker_deployment::Entity",
        from = "Column::DeploymentId",
        to = "super::worker_deployment::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkerDeploymentMachine_deploymentId_fkey"
    )]
    Deployment,
}

impl Related<super::worker_deployment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Deployment.def()
    }
}

#[async_trait::async_trait]
impl ActiveModelBehavior for ActiveModel {
    async fn before_save<C>(mut self, _db: &C, insert: bool) -> Result<Self, DbErr>
    where
        C: ConnectionTrait,
    {
        let now = chrono::Utc::now().trunc_subsecs(3);
        if insert && self.created_at.is_not_set() {
            self.created_at = Set(now.naive_utc());
        }
        if !self.updated_at.is_set() {
            self.updated_at = Set(now.naive_utc());
        }
        Ok(self)
    }
}
