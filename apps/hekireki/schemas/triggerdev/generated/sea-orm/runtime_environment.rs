use super::environment_pause_source::EnvironmentPauseSource;
use super::runtime_environment_type::RuntimeEnvironmentType;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "RuntimeEnvironment")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(column_type = "Text")]
    pub slug: String,
    #[sea_orm(unique)]
    #[sea_orm(column_name = "apiKey", column_type = "Text")]
    pub api_key: Option<String>,
    /// Non-null prevents the root API key from being returned to users.
    #[sea_orm(
        column_name = "rootApiKeyHiddenAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub root_api_key_hidden_at: Option<DateTime>,
    /// Non-null disables automatic root key injection into new deployed attempts.
    #[sea_orm(
        column_name = "rootKeyInjectionDisabledAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub root_key_injection_disabled_at: Option<DateTime>,
    /// Public ES256 JWK that verifies the environment's server-signed public JWTs.
    #[sea_orm(column_name = "publicJwtVerificationKey", column_type = "JsonBinary")]
    pub public_jwt_verification_key: Option<Json>,
    /// The matching private key and the waitpoint callback secret, encrypted with the environment
    /// key. Created on first use together with `publicJwtVerificationKey`.
    #[sea_orm(column_name = "serverSigningSecrets", column_type = "JsonBinary")]
    pub server_signing_secrets: Option<Json>,
    /// @deprecated was for v2
    #[sea_orm(unique)]
    #[sea_orm(column_name = "pkApiKey", column_type = "Text")]
    pub pk_api_key: String,
    #[sea_orm(default_value = "DEVELOPMENT")]
    pub r#type: RuntimeEnvironmentType,
    /// If true, this environment has branches and is treated differently in the dashboard/API
    /// NB: this flag is NOT used for Development branches, instead (type, parentEnvironmentId) = (DEVELOPMENT, NULL) is used
    #[sea_orm(column_name = "isBranchableEnvironment", default_value = false)]
    pub is_branchable_environment: bool,
    #[sea_orm(column_name = "branchName", column_type = "Text")]
    pub branch_name: Option<String>,
    #[sea_orm(column_name = "parentEnvironmentId", column_type = "Text")]
    pub parent_environment_id: Option<String>,
    /// Only configured on the PREVIEW root. Null disables automatic archiving.
    #[sea_orm(column_name = "previewAutoArchiveAfterDays")]
    pub preview_auto_archive_after_days: Option<i32>,
    #[sea_orm(
        column_name = "previewAutoArchiveExcludedBranches",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub preview_auto_archive_excluded_branches: Vec<String>,
    /// Durable per-project cleanup progress. Null next-check disables scheduling.
    #[sea_orm(
        column_name = "previewAutoArchiveNextCheckAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub preview_auto_archive_next_check_at: Option<DateTime>,
    #[sea_orm(
        column_name = "previewAutoArchiveCursorCreatedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub preview_auto_archive_cursor_created_at: Option<DateTime>,
    #[sea_orm(column_name = "previewAutoArchiveCursorId", column_type = "Text")]
    pub preview_auto_archive_cursor_id: Option<String>,
    #[sea_orm(column_type = "JsonBinary")]
    pub git: Option<Json>,
    /// When set API calls will fail
    #[sea_orm(column_name = "archivedAt", column_type = "custom(\"timestamp(3)\")")]
    pub archived_at: Option<DateTime>,
    /// A memorable code for the environment
    #[sea_orm(column_type = "Text")]
    pub shortcode: String,
    #[sea_orm(column_name = "maximumConcurrencyLimit", default_value = 5)]
    pub maximum_concurrency_limit: i32,
    #[sea_orm(
        column_name = "concurrencyLimitBurstFactor",
        column_type = "Decimal(Some((4, 2)))",
        default_value = 2
    )]
    pub concurrency_limit_burst_factor: Decimal,
    #[sea_orm(default_value = false)]
    pub paused: bool,
    #[sea_orm(column_name = "pauseSource")]
    pub pause_source: Option<EnvironmentPauseSource>,
    #[sea_orm(column_name = "autoEnableInternalSources", default_value = true)]
    pub auto_enable_internal_sources: bool,
    #[sea_orm(column_name = "organizationId", column_type = "Text")]
    pub organization_id: String,
    #[sea_orm(column_name = "projectId", column_type = "Text")]
    pub project_id: String,
    #[sea_orm(column_name = "orgMemberId", column_type = "Text")]
    pub org_member_id: Option<String>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    /// Allows us to customize the built-in environment variables for a specific environment, like TRIGGER_OTEL_SPAN_ATTRIBUTE_VALUE_LENGTH_LIMIT
    #[sea_orm(
        column_name = "builtInEnvironmentVariableOverrides",
        column_type = "JsonBinary"
    )]
    pub built_in_environment_variable_overrides: Option<Json>,
    /// The skew protection thresholds: { environment?: T, tasks?: { <task id>: T } } with
    /// T = { version, setAt, setBy? }. Null when none is set. A session on a version before its
    /// threshold (the higher of the environment's and its task's) moves to the current deployment
    /// the next time it's used. Read on every session append, through the authenticated environment.
    #[sea_orm(column_name = "skewProtectionThresholds", column_type = "JsonBinary")]
    pub skew_protection_thresholds: Option<Json>,
    #[sea_orm(column_name = "tunnelId", column_type = "Text")]
    pub tunnel_id: Option<String>,
    #[sea_orm(column_name = "currentSessionId", column_type = "Text")]
    pub current_session_id: Option<String>,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(
        belongs_to = "super::runtime_environment::Entity",
        from = "Column::ParentEnvironmentId",
        to = "super::runtime_environment::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "RuntimeEnvironment_parentEnvironmentId_fkey"
    )]
    ParentEnvironment,
    #[sea_orm(
        belongs_to = "super::organization::Entity",
        from = "Column::OrganizationId",
        to = "super::organization::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "RuntimeEnvironment_organizationId_fkey"
    )]
    Organization,
    #[sea_orm(
        belongs_to = "super::project::Entity",
        from = "Column::ProjectId",
        to = "super::project::Column::Id",
        on_update = "Cascade",
        on_delete = "Cascade",
        fk_name = "RuntimeEnvironment_projectId_fkey"
    )]
    Project,
    #[sea_orm(
        belongs_to = "super::org_member::Entity",
        from = "Column::OrgMemberId",
        to = "super::org_member::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "RuntimeEnvironment_orgMemberId_fkey"
    )]
    OrgMember,
    #[sea_orm(
        belongs_to = "super::runtime_environment_session::Entity",
        from = "Column::CurrentSessionId",
        to = "super::runtime_environment_session::Column::Id",
        on_update = "Cascade",
        on_delete = "SetNull",
        fk_name = "RuntimeEnvironment_currentSessionId_fkey"
    )]
    CurrentSession,
    #[sea_orm(has_many = "super::environment_encryption_key::Entity")]
    EncryptionKeys,
    #[sea_orm(
        has_many = "super::runtime_environment::Entity",
        from = "Column::Id",
        to = "super::runtime_environment::Column::ParentEnvironmentId"
    )]
    ChildEnvironments,
    #[sea_orm(has_many = "super::skew_protection_threshold_change::Entity")]
    SkewProtectionThresholdChanges,
    #[sea_orm(has_many = "super::background_worker::Entity")]
    BackgroundWorkers,
    #[sea_orm(has_many = "super::background_worker_task::Entity")]
    BackgroundWorkerTasks,
    #[sea_orm(has_many = "super::task_run::Entity")]
    TaskRuns,
    #[sea_orm(has_many = "super::task_queue::Entity")]
    TaskQueues,
    #[sea_orm(has_many = "super::environment_variable_value::Entity")]
    EnvironmentVariableValues,
    #[sea_orm(has_many = "super::environment_variable_ignore::Entity")]
    EnvironmentVariableIgnores,
    #[sea_orm(has_many = "super::checkpoint::Entity")]
    Checkpoints,
    #[sea_orm(has_many = "super::worker_deployment::Entity")]
    WorkerDeployments,
    #[sea_orm(has_many = "super::worker_deployment_promotion::Entity")]
    WorkerDeploymentPromotions,
    #[sea_orm(has_many = "super::task_run_attempt::Entity")]
    TaskRunAttempts,
    #[sea_orm(has_many = "super::checkpoint_restore_event::Entity")]
    CheckpointRestoreEvent,
    #[sea_orm(has_many = "super::task_schedule_instance::Entity")]
    TaskScheduleInstances,
    #[sea_orm(has_many = "super::project_alert::Entity")]
    Alerts,
    #[sea_orm(
        has_many = "super::runtime_environment_session::Entity",
        from = "Column::Id",
        to = "super::runtime_environment_session::Column::EnvironmentId"
    )]
    Sessions,
    #[sea_orm(has_many = "super::task_run_number_counter::Entity")]
    TaskRunNumberCounter,
    #[sea_orm(has_many = "super::task_run_checkpoint::Entity")]
    TaskRunCheckpoints,
    #[sea_orm(has_many = "super::waitpoint::Entity")]
    Waitpoints,
    #[sea_orm(has_many = "super::worker_instance::Entity")]
    WorkerInstances,
    #[sea_orm(has_many = "super::waitpoint_tag::Entity")]
    WaitpointTags,
    #[sea_orm(has_many = "super::bulk_action_group::Entity")]
    BulkActionGroup,
    #[sea_orm(has_many = "super::customer_query::Entity")]
    CustomerQueries,
    #[sea_orm(has_many = "super::prompt::Entity")]
    Prompts,
    #[sea_orm(has_many = "super::playground_conversation::Entity")]
    PlaygroundConversations,
    #[sea_orm(has_many = "super::error_group_state::Entity")]
    ErrorGroupStates,
    #[sea_orm(has_many = "super::task_identifier::Entity")]
    TaskIdentifiers,
    #[sea_orm(has_many = "super::api_key::Entity")]
    ApiKeys,
    #[sea_orm(has_many = "super::revoked_api_key::Entity")]
    RevokedApiKeys,
    #[sea_orm(has_one = "super::environment_encryption_policy::Entity")]
    EncryptionPolicy,
    #[sea_orm(has_one = "super::trusted_deploy_environment::Entity")]
    TrustedDeployGrant,
}

impl Related<super::runtime_environment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ParentEnvironment.def()
    }
}

impl Related<super::organization::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Organization.def()
    }
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Project.def()
    }
}

impl Related<super::org_member::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::OrgMember.def()
    }
}

impl Related<super::runtime_environment_session::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CurrentSession.def()
    }
}

impl Related<super::environment_encryption_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EncryptionKeys.def()
    }
}

impl Related<super::skew_protection_threshold_change::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SkewProtectionThresholdChanges.def()
    }
}

impl Related<super::background_worker::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BackgroundWorkers.def()
    }
}

impl Related<super::background_worker_task::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BackgroundWorkerTasks.def()
    }
}

impl Related<super::task_run::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskRuns.def()
    }
}

impl Related<super::task_queue::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskQueues.def()
    }
}

impl Related<super::environment_variable_value::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EnvironmentVariableValues.def()
    }
}

impl Related<super::environment_variable_ignore::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EnvironmentVariableIgnores.def()
    }
}

impl Related<super::checkpoint::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Checkpoints.def()
    }
}

impl Related<super::worker_deployment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerDeployments.def()
    }
}

impl Related<super::worker_deployment_promotion::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerDeploymentPromotions.def()
    }
}

impl Related<super::task_run_attempt::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskRunAttempts.def()
    }
}

impl Related<super::checkpoint_restore_event::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CheckpointRestoreEvent.def()
    }
}

impl Related<super::task_schedule_instance::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskScheduleInstances.def()
    }
}

impl Related<super::project_alert::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Alerts.def()
    }
}

impl Related<super::task_run_number_counter::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskRunNumberCounter.def()
    }
}

impl Related<super::task_run_checkpoint::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskRunCheckpoints.def()
    }
}

impl Related<super::waitpoint::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Waitpoints.def()
    }
}

impl Related<super::worker_instance::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerInstances.def()
    }
}

impl Related<super::waitpoint_tag::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WaitpointTags.def()
    }
}

impl Related<super::bulk_action_group::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::BulkActionGroup.def()
    }
}

impl Related<super::customer_query::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CustomerQueries.def()
    }
}

impl Related<super::prompt::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Prompts.def()
    }
}

impl Related<super::playground_conversation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::PlaygroundConversations.def()
    }
}

impl Related<super::error_group_state::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ErrorGroupStates.def()
    }
}

impl Related<super::task_identifier::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TaskIdentifiers.def()
    }
}

impl Related<super::api_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ApiKeys.def()
    }
}

impl Related<super::revoked_api_key::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::RevokedApiKeys.def()
    }
}

impl Related<super::environment_encryption_policy::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::EncryptionPolicy.def()
    }
}

impl Related<super::trusted_deploy_environment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::TrustedDeployGrant.def()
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
