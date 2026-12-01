use super::support_access_mode::SupportAccessMode;
use chrono::SubsecRound;
use sea_orm::entity::prelude::*;
use sea_orm::Set;
use serde::{Deserialize, Serialize};

#[derive(Clone, Debug, PartialEq, Eq, DeriveEntityModel, Serialize, Deserialize)]
#[sea_orm(table_name = "Organization")]
pub struct Model {
    #[sea_orm(primary_key, auto_increment = false)]
    #[sea_orm(column_type = "Text")]
    pub id: String,
    #[sea_orm(unique)]
    #[sea_orm(column_type = "Text")]
    pub slug: String,
    #[sea_orm(column_type = "Text")]
    pub title: String,
    #[sea_orm(column_name = "maximumExecutionTimePerRunInMs", default_value = 900000)]
    pub maximum_execution_time_per_run_in_ms: i32,
    #[sea_orm(column_name = "maximumConcurrencyLimit", default_value = 10)]
    pub maximum_concurrency_limit: i32,
    /// This is deprecated and will be removed in the future
    #[sea_orm(column_name = "maximumSchedulesLimit", default_value = 5)]
    pub maximum_schedules_limit: i32,
    #[sea_orm(column_name = "maximumDevQueueSize")]
    pub maximum_dev_queue_size: Option<i32>,
    #[sea_orm(column_name = "maximumDeployedQueueSize")]
    pub maximum_deployed_queue_size: Option<i32>,
    #[sea_orm(
        column_name = "createdAt",
        column_type = "custom(\"timestamp(3)\")",
        default_expr = "Expr::current_timestamp()"
    )]
    pub created_at: DateTime,
    #[sea_orm(column_name = "updatedAt", column_type = "custom(\"timestamp(3)\")")]
    pub updated_at: DateTime,
    #[sea_orm(column_name = "deletedAt", column_type = "custom(\"timestamp(3)\")")]
    pub deleted_at: Option<DateTime>,
    #[sea_orm(column_name = "companySize", column_type = "Text")]
    pub company_size: Option<String>,
    #[sea_orm(column_name = "onboardingData", column_type = "JsonBinary")]
    pub onboarding_data: Option<Json>,
    #[sea_orm(column_type = "JsonBinary")]
    pub avatar: Option<Json>,
    #[sea_orm(column_name = "runsEnabled", default_value = true)]
    pub runs_enabled: bool,
    #[sea_orm(column_name = "v3Enabled", default_value = false)]
    pub is_activated: bool,
    /// @deprecated
    #[sea_orm(column_name = "v2Enabled", default_value = false)]
    pub v2_enabled: bool,
    /// @deprecated
    #[sea_orm(column_name = "v2MarqsEnabled", default_value = false)]
    pub v2_marqs_enabled: bool,
    /// @deprecated
    #[sea_orm(column_name = "hasRequestedV3", default_value = false)]
    pub has_requested_v3: bool,
    #[sea_orm(column_name = "apiRateLimiterConfig", column_type = "JsonBinary")]
    pub api_rate_limiter_config: Option<Json>,
    #[sea_orm(column_name = "realtimeRateLimiterConfig", column_type = "JsonBinary")]
    pub realtime_rate_limiter_config: Option<Json>,
    #[sea_orm(column_name = "batchRateLimitConfig", column_type = "JsonBinary")]
    pub batch_rate_limit_config: Option<Json>,
    #[sea_orm(
        column_name = "batchQueueConcurrencyConfig",
        column_type = "JsonBinary"
    )]
    pub batch_queue_concurrency_config: Option<Json>,
    /// Buffered tasks ingest rate limit (RateLimiterConfig), applied per environment. Null uses the env defaults.
    #[sea_orm(column_name = "bufferRateLimitConfig", column_type = "JsonBinary")]
    pub buffer_rate_limit_config: Option<Json>,
    /// Webhook limits from the org's plan or the back office: { maxWaitersPerEnvironment, maxWaitersPerEndpoint, concurrency }. Null uses the env defaults.
    #[sea_orm(column_name = "webhookLimitsConfig", column_type = "JsonBinary")]
    pub webhook_limits_config: Option<Json>,
    #[sea_orm(column_name = "featureFlags", column_type = "JsonBinary")]
    pub feature_flags: Option<Json>,
    #[sea_orm(column_name = "maximumProjectCount", default_value = 25)]
    pub maximum_project_count: i32,
    /// Maximum session lifetime in seconds for members of this organization.
    /// When set, caps each member's User.sessionDuration. The most restrictive cap across
    /// all of a user's orgs (excluding nulls) wins.
    #[sea_orm(column_name = "maxSessionDuration")]
    pub max_session_duration: Option<i32>,
    /// S2 basin that holds this org's realtime streams. Null until the
    /// per-org basin has been provisioned (OSS / s2-lite installs leave
    /// it null forever; reads fall back to the global basin env var).
    /// Set once at provisioning time; retention is reconfigured in-place
    /// when the org's plan changes.
    #[sea_orm(column_name = "streamBasinName", column_type = "Text")]
    pub stream_basin_name: Option<String>,
    #[sea_orm(column_name = "supportAccessMode", default_value = "ALLOW")]
    pub support_access_mode: SupportAccessMode,
    #[sea_orm(
        column_name = "supportAccessModeUpdatedAt",
        column_type = "custom(\"timestamp(3)\")"
    )]
    pub support_access_mode_updated_at: Option<DateTime>,
    #[sea_orm(column_name = "supportAccessModeUpdatedById", column_type = "Text")]
    pub support_access_mode_updated_by_id: Option<String>,
    /// When true, members without MFA are locked out of the dashboard and CLI until they set it up.
    #[sea_orm(column_name = "mfaRequired", default_value = false)]
    pub mfa_required: bool,
    /// Dashboard actions that need an MFA check within the step-up window (see MfaStepUpAction in the webapp).
    #[sea_orm(
        column_name = "mfaStepUpActions",
        column_type = "Array(RcOrArc::new(ColumnType::Text))"
    )]
    pub mfa_step_up_actions: Vec<String>,
    #[sea_orm(column_name = "mfaStepUpWindowMinutes", default_value = 5)]
    pub mfa_step_up_window_minutes: i32,
}

#[derive(Copy, Clone, Debug, EnumIter, DeriveRelation)]
pub enum Relation {
    #[sea_orm(has_many = "super::runtime_environment::Entity")]
    Environments,
    #[sea_orm(has_many = "super::project::Entity")]
    Projects,
    #[sea_orm(has_many = "super::org_member::Entity")]
    Members,
    #[sea_orm(has_many = "super::org_member_invite::Entity")]
    Invites,
    #[sea_orm(has_many = "super::organization_integration::Entity")]
    OrganizationIntegrations,
    #[sea_orm(has_many = "super::organization_access_token::Entity")]
    OrganizationAccessTokens,
    #[sea_orm(has_many = "super::worker_instance_group::Entity")]
    WorkerGroups,
    #[sea_orm(has_many = "super::worker_instance::Entity")]
    WorkerInstances,
    #[sea_orm(has_many = "super::github_app_installation::Entity")]
    GithubAppInstallations,
    #[sea_orm(has_many = "super::customer_query::Entity")]
    CustomerQueries,
    #[sea_orm(has_many = "super::metrics_dashboard::Entity")]
    MetricsDashboards,
    #[sea_orm(has_many = "super::prompt::Entity")]
    Prompts,
    #[sea_orm(has_many = "super::platform_notification::Entity")]
    PlatformNotifications,
    #[sea_orm(has_many = "super::error_group_state::Entity")]
    ErrorGroupStates,
    #[sea_orm(has_many = "super::support_access_request::Entity")]
    SupportAccessRequests,
    #[sea_orm(has_many = "super::mcp_tool_policy::Entity")]
    McpToolPolicies,
    #[sea_orm(has_many = "super::mcp_client_block::Entity")]
    McpClientBlocks,
    #[sea_orm(has_one = "super::mcp_organization_policy::Entity")]
    McpPolicy,
}

impl Related<super::runtime_environment::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Environments.def()
    }
}

impl Related<super::project::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Projects.def()
    }
}

impl Related<super::org_member::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Members.def()
    }
}

impl Related<super::org_member_invite::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Invites.def()
    }
}

impl Related<super::organization_integration::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::OrganizationIntegrations.def()
    }
}

impl Related<super::organization_access_token::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::OrganizationAccessTokens.def()
    }
}

impl Related<super::worker_instance_group::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerGroups.def()
    }
}

impl Related<super::worker_instance::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::WorkerInstances.def()
    }
}

impl Related<super::github_app_installation::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::GithubAppInstallations.def()
    }
}

impl Related<super::customer_query::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::CustomerQueries.def()
    }
}

impl Related<super::metrics_dashboard::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::MetricsDashboards.def()
    }
}

impl Related<super::prompt::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::Prompts.def()
    }
}

impl Related<super::platform_notification::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::PlatformNotifications.def()
    }
}

impl Related<super::error_group_state::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::ErrorGroupStates.def()
    }
}

impl Related<super::support_access_request::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::SupportAccessRequests.def()
    }
}

impl Related<super::mcp_tool_policy::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::McpToolPolicies.def()
    }
}

impl Related<super::mcp_client_block::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::McpClientBlocks.def()
    }
}

impl Related<super::mcp_organization_policy::Entity> for Entity {
    fn to() -> RelationDef {
        Relation::McpPolicy.def()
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
