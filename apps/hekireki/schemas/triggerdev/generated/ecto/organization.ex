defmodule Trigger.Organization do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          slug: String.t(),
          title: String.t(),
          maximum_execution_time_per_run_in_ms: integer(),
          maximum_concurrency_limit: integer(),
          maximum_schedules_limit: integer(),
          maximum_dev_queue_size: integer() | nil,
          maximum_deployed_queue_size: integer() | nil,
          deleted_at: DateTime.t() | nil,
          company_size: String.t() | nil,
          onboarding_data: map() | list() | String.t() | number() | boolean() | nil,
          avatar: map() | list() | String.t() | number() | boolean() | nil,
          runs_enabled: boolean(),
          is_activated: boolean(),
          v2_enabled: boolean(),
          v2_marqs_enabled: boolean(),
          has_requested_v3: boolean(),
          api_rate_limiter_config: map() | list() | String.t() | number() | boolean() | nil,
          realtime_rate_limiter_config: map() | list() | String.t() | number() | boolean() | nil,
          batch_rate_limit_config: map() | list() | String.t() | number() | boolean() | nil,
          batch_queue_concurrency_config: map() | list() | String.t() | number() | boolean() | nil,
          buffer_rate_limit_config: map() | list() | String.t() | number() | boolean() | nil,
          webhook_limits_config: map() | list() | String.t() | number() | boolean() | nil,
          feature_flags: map() | list() | String.t() | number() | boolean() | nil,
          maximum_project_count: integer(),
          max_session_duration: integer() | nil,
          stream_basin_name: String.t() | nil,
          support_access_mode: atom(),
          support_access_mode_updated_at: DateTime.t() | nil,
          support_access_mode_updated_by_id: String.t() | nil,
          mfa_required: boolean(),
          mfa_step_up_actions: [String.t()],
          mfa_step_up_window_minutes: integer(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          mcp_policy: Trigger.McpOrganizationPolicy.t() | nil,
          environments: [Trigger.RuntimeEnvironment.t()],
          projects: [Trigger.Project.t()],
          members: [Trigger.OrgMember.t()],
          invites: [Trigger.OrgMemberInvite.t()],
          organization_integrations: [Trigger.OrganizationIntegration.t()],
          organization_access_tokens: [Trigger.OrganizationAccessToken.t()],
          worker_groups: [Trigger.WorkerInstanceGroup.t()],
          worker_instances: [Trigger.WorkerInstance.t()],
          github_app_installations: [Trigger.GithubAppInstallation.t()],
          customer_queries: [Trigger.CustomerQuery.t()],
          metrics_dashboards: [Trigger.MetricsDashboard.t()],
          prompts: [Trigger.Prompt.t()],
          platform_notifications: [Trigger.PlatformNotification.t()],
          error_group_states: [Trigger.ErrorGroupState.t()],
          support_access_requests: [Trigger.SupportAccessRequest.t()],
          mcp_tool_policies: [Trigger.McpToolPolicy.t()],
          mcp_client_blocks: [Trigger.McpClientBlock.t()]
        }

  schema "Organization" do
    field(:id, :string, primary_key: true)
    field(:slug, :string)
    field(:title, :string)
    field(:maximum_execution_time_per_run_in_ms, :integer, default: 900000, source: :maximumExecutionTimePerRunInMs)
    field(:maximum_concurrency_limit, :integer, default: 10, source: :maximumConcurrencyLimit)
    # This is deprecated and will be removed in the future
    field(:maximum_schedules_limit, :integer, default: 5, source: :maximumSchedulesLimit)
    field(:maximum_dev_queue_size, :integer, source: :maximumDevQueueSize)
    field(:maximum_deployed_queue_size, :integer, source: :maximumDeployedQueueSize)
    field(:deleted_at, Trigger.PrismaDateTime, source: :deletedAt)
    field(:company_size, :string, source: :companySize)
    field(:onboarding_data, Trigger.PrismaJson, source: :onboardingData)
    field(:avatar, Trigger.PrismaJson)
    field(:runs_enabled, :boolean, default: true, source: :runsEnabled)
    field(:is_activated, :boolean, default: false, source: :v3Enabled)
    # @deprecated
    field(:v2_enabled, :boolean, default: false, source: :v2Enabled)
    # @deprecated
    field(:v2_marqs_enabled, :boolean, default: false, source: :v2MarqsEnabled)
    # @deprecated
    field(:has_requested_v3, :boolean, default: false, source: :hasRequestedV3)
    field(:api_rate_limiter_config, Trigger.PrismaJson, source: :apiRateLimiterConfig)
    field(:realtime_rate_limiter_config, Trigger.PrismaJson, source: :realtimeRateLimiterConfig)
    field(:batch_rate_limit_config, Trigger.PrismaJson, source: :batchRateLimitConfig)
    field(:batch_queue_concurrency_config, Trigger.PrismaJson, source: :batchQueueConcurrencyConfig)
    # Buffered tasks ingest rate limit (RateLimiterConfig), applied per environment. Null uses the env defaults.
    field(:buffer_rate_limit_config, Trigger.PrismaJson, source: :bufferRateLimitConfig)
    # Webhook limits from the org's plan or the back office: { maxWaitersPerEnvironment, maxWaitersPerEndpoint, concurrency }. Null uses the env defaults.
    field(:webhook_limits_config, Trigger.PrismaJson, source: :webhookLimitsConfig)
    field(:feature_flags, Trigger.PrismaJson, source: :featureFlags)
    field(:maximum_project_count, :integer, default: 25, source: :maximumProjectCount)
    # Maximum session lifetime in seconds for members of this organization.
    # When set, caps each member's User.sessionDuration. The most restrictive cap across
    # all of a user's orgs (excluding nulls) wins.
    field(:max_session_duration, :integer, source: :maxSessionDuration)
    # S2 basin that holds this org's realtime streams. Null until the
    # per-org basin has been provisioned (OSS / s2-lite installs leave
    # it null forever; reads fall back to the global basin env var).
    # Set once at provisioning time; retention is reconfigured in-place
    # when the org's plan changes.
    field(:stream_basin_name, :string, source: :streamBasinName)
    field(:support_access_mode, Ecto.Enum, values: [:ALLOW, :REQUIRES_REQUEST, :DISALLOW], default: :ALLOW, source: :supportAccessMode)
    field(:support_access_mode_updated_at, Trigger.PrismaDateTime, source: :supportAccessModeUpdatedAt)
    field(:support_access_mode_updated_by_id, :string, source: :supportAccessModeUpdatedById)
    # When true, members without MFA are locked out of the dashboard and CLI until they set it up.
    field(:mfa_required, :boolean, default: false, source: :mfaRequired)
    # Dashboard actions that need an MFA check within the step-up window (see MfaStepUpAction in the webapp).
    field(:mfa_step_up_actions, {:array, :string}, source: :mfaStepUpActions)
    field(:mfa_step_up_window_minutes, :integer, default: 5, source: :mfaStepUpWindowMinutes)
    has_one(:mcp_policy, Trigger.McpOrganizationPolicy, foreign_key: :organization_id, references: :id)
    has_many(:environments, Trigger.RuntimeEnvironment, foreign_key: :organization_id, references: :id)
    has_many(:projects, Trigger.Project, foreign_key: :organization_id, references: :id)
    has_many(:members, Trigger.OrgMember, foreign_key: :organization_id, references: :id)
    has_many(:invites, Trigger.OrgMemberInvite, foreign_key: :organization_id, references: :id)
    has_many(:organization_integrations, Trigger.OrganizationIntegration, foreign_key: :organization_id, references: :id)
    has_many(:organization_access_tokens, Trigger.OrganizationAccessToken, foreign_key: :organization_id, references: :id)
    has_many(:worker_groups, Trigger.WorkerInstanceGroup, foreign_key: :organization_id, references: :id)
    has_many(:worker_instances, Trigger.WorkerInstance, foreign_key: :organization_id, references: :id)
    has_many(:github_app_installations, Trigger.GithubAppInstallation, foreign_key: :organization_id, references: :id)
    has_many(:customer_queries, Trigger.CustomerQuery, foreign_key: :organization_id, references: :id)
    has_many(:metrics_dashboards, Trigger.MetricsDashboard, foreign_key: :organization_id, references: :id)
    has_many(:prompts, Trigger.Prompt, foreign_key: :organization_id, references: :id)
    has_many(:platform_notifications, Trigger.PlatformNotification, foreign_key: :organization_id, references: :id)
    has_many(:error_group_states, Trigger.ErrorGroupState, foreign_key: :organization_id, references: :id)
    has_many(:support_access_requests, Trigger.SupportAccessRequest, foreign_key: :organization_id, references: :id)
    has_many(:mcp_tool_policies, Trigger.McpToolPolicy, foreign_key: :organization_id, references: :id)
    has_many(:mcp_client_blocks, Trigger.McpClientBlock, foreign_key: :organization_id, references: :id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end