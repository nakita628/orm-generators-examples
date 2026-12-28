use super::deployment_initiated_by_credential::DeploymentInitiatedByCredential;
use super::worker_deployment_status::WorkerDeploymentStatus;
use super::worker_deployment_type::WorkerDeploymentType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "WorkerDeployment")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_name = "contentHash", column_type = "Text")]
    pub content_hash: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "friendlyId", column_type = "Text")]
    pub friendly_id: String,
    #[sea_orm(column_name = "shortCode", column_type = "Text")]
    pub short_code: String,
    #[sea_orm(column_type = "Text")]
    pub version: String,
    #[sea_orm(column_type = "Text")]
    pub runtime: Option<String>,
    #[sea_orm(column_name = "runtimeVersion", column_type = "Text")]
    pub runtime_version: Option<String>,
    /// CLI version that initiated the deploy, stamped at initialization or worker upload
    #[sea_orm(column_name = "cliVersion", column_type = "Text")]
    pub cli_version: Option<String>,
    #[sea_orm(column_name = "imageReference", column_type = "Text")]
    pub image_reference: Option<String>,
    #[sea_orm(
        column_name = "imagePlatform",
        column_type = "Text",
        default_value = "linux/amd64"
    )]
    pub image_platform: String,
    /// Key of the microVM template prebuilt from this deployment's image, set when the builder succeeds
    #[sea_orm(column_name = "templateKey", column_type = "Text")]
    pub template_key: Option<String>,
    /// Object key of the full index snapshot in the deployment index store. Set only after the upload succeeds.
    #[sea_orm(column_name = "indexObjectKey", column_type = "Text")]
    pub index_object_key: Option<String>,
    /// sha256 hex of the snapshot's uncompressed JSON
    #[sea_orm(column_name = "indexSha256", column_type = "Text")]
    pub index_sha256: Option<String>,
    #[sea_orm(column_name = "indexFormatVersion")]
    pub index_format_version: Option<i32>,
    #[sea_orm(column_name = "externalBuildData", column_type = "JsonBinary")]
    pub external_build_data: Option<Json>,
    #[sea_orm(column_name = "buildServerMetadata", column_type = "JsonBinary")]
    pub build_server_metadata: Option<Json>,
    /// Encrypted build-time env vars for pre-bundled (fromBundle) deploys, as an
    /// EncryptedSecretValue envelope. Kept for the redeploy window, then cleared by a sweep.
    #[sea_orm(column_name = "buildEnvVars", column_type = "JsonBinary")]
    pub build_env_vars: Option<Json>,
    /// Names a variable sync in this deploy did not write, because builds cannot read them
    #[sea_orm(
        column_name = "syncSkippedEnvVars",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub sync_skipped_env_vars: Vec<String>,
    #[sea_orm(default_value = "PENDING")]
    pub status: WorkerDeploymentStatus,
    #[sea_orm(default_value = "V1")]
    pub r#type: WorkerDeploymentType,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "environmentId", column_type = "Text")]
    pub environment_id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "workerId", column_type = "Text")]
    pub worker_id: Option<String>,
    #[sea_orm(column_name = "triggeredById", column_type = "Text")]
    pub triggered_by_id: Option<String>,
    #[sea_orm(column_name = "triggeredVia", column_type = "Text")]
    pub triggered_via: Option<String>,
    #[sea_orm(column_name = "commitSHA", column_type = "Text")]
    pub commit_sha: Option<String>,
    #[sea_orm(column_name = "externalId", column_type = "Text")]
    pub external_id: Option<String>,
    /// The kind of credential that started the deployment. Null when unknown.
    #[sea_orm(column_name = "initiatedByCredential")]
    pub initiated_by_credential: Option<DeploymentInitiatedByCredential>,
    #[sea_orm(column_name = "startedAt", column_type = "custom(\"timestamp(3)\")")]
    pub started_at: Option<DateTime>,
    #[sea_orm(column_name = "installedAt", column_type = "custom(\"timestamp(3)\")")]
    pub installed_at: Option<DateTime>,
    #[sea_orm(column_name = "builtAt", column_type = "custom(\"timestamp(3)\")")]
    pub built_at: Option<DateTime>,
    #[sea_orm(column_name = "deployedAt", column_type = "custom(\"timestamp(3)\")")]
    pub deployed_at: Option<DateTime>,
    #[sea_orm(column_name = "failedAt", column_type = "custom(\"timestamp(3)\")")]
    pub failed_at: Option<DateTime>,
    #[sea_orm(column_name = "errorData", column_type = "JsonBinary")]
    pub error_data: Option<Json>,
    #[sea_orm(column_name = "canceledAt", column_type = "custom(\"timestamp(3)\")")]
    pub canceled_at: Option<DateTime>,
    #[sea_orm(column_name = "canceledReason", column_type = "Text")]
    pub canceled_reason: Option<String>,
    /// The newer GitHub build that superseded this one while it was still queued
    #[sea_orm(column_name = "supersededById", column_type = "Text")]
    pub superseded_by_id: Option<String>,
    #[sea_orm(column_type = "JsonBinary")]
    pub git: Option<Json>,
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
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkerDeployment_projectId_fkey"
    )]
    Project,
    #[sea_orm(
        belongs_to = "super::runtime_environment::Entity",
        from = "Column::EnvironmentId",
        to = "super::runtime_environment::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkerDeployment_environmentId_fkey"
    )]
    Environment,
    #[sea_orm(
        belongs_to = "super::background_worker::Entity",
        from = "Column::WorkerId",
        to = "super::background_worker::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "WorkerDeployment_workerId_fkey"
    )]
    Worker,
    #[sea_orm(
        belongs_to = "super::user::Entity",
        from = "Column::TriggeredById",
        to = "super::user::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "WorkerDeployment_triggeredById_fkey"
    )]
    TriggeredBy,
    #[sea_orm(has_many = "super::worker_deployment_promotion::Entity")]
    Promotions,
    #[sea_orm(has_many = "super::worker_deployment_machine::Entity")]
    Machines,
    #[sea_orm(has_many = "super::project_alert::Entity")]
    Alerts,
    #[sea_orm(has_many = "super::worker_instance::Entity")]
    WorkerInstance,
    #[sea_orm(has_many = "super::integration_deployment::Entity")]
    IntegrationDeployments,
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::runtime_environment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Environment.def()
    }
}

impl Related<super::background_worker::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Worker.def()
    }
}

impl Related<super::user::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TriggeredBy.def()
    }
}

impl Related<super::worker_deployment_promotion::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Promotions.def()
    }
}

impl Related<super::worker_deployment_machine::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Machines.def()
    }
}

impl Related<super::project_alert::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Alerts.def()
    }
}

impl Related<super::worker_instance::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerInstance.def()
    }
}

impl Related<super::integration_deployment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::IntegrationDeployments.def()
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
