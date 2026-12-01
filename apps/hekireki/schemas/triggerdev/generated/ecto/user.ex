defmodule Trigger.User do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          email: String.t(),
          pending_email: String.t() | nil,
          authentication_method: atom(),
          authentication_profile: map() | list() | String.t() | number() | boolean() | nil,
          authentication_extra_params: map() | list() | String.t() | number() | boolean() | nil,
          auth_identifier: String.t() | nil,
          display_name: String.t() | nil,
          name: String.t() | nil,
          avatar_url: String.t() | nil,
          admin: boolean(),
          dashboard_preferences: map() | list() | String.t() | number() | boolean() | nil,
          is_on_cloud_waitlist: boolean(),
          feature_cloud: boolean(),
          is_on_hosted_repo_waitlist: boolean(),
          marketing_emails: boolean(),
          confirmed_basic_details: boolean(),
          referral_source: String.t() | nil,
          onboarding_data: map() | list() | String.t() | number() | boolean() | nil,
          mfa_enabled_at: DateTime.t() | nil,
          mfa_last_used_code: String.t() | nil,
          session_duration: integer(),
          next_session_end: DateTime.t() | nil,
          sessions_valid_after: DateTime.t() | nil,
          revoked_sessions: [DateTime.t()],
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          mfa_secret_reference: Trigger.SecretReference.t() | nil,
          invitation_code: Trigger.InvitationCode.t() | nil,
          org_memberships: [Trigger.OrgMember.t()],
          sent_invites: [Trigger.OrgMemberInvite.t()],
          personal_access_tokens: [Trigger.PersonalAccessToken.t()],
          created_api_keys: [Trigger.ApiKey.t()],
          deployments: [Trigger.WorkerDeployment.t()],
          backup_codes: [Trigger.MfaBackupCode.t()],
          bulk_actions: [Trigger.BulkActionGroup.t()],
          impersonations_performed: [Trigger.ImpersonationAuditLog.t()],
          impersonations_received: [Trigger.ImpersonationAuditLog.t()],
          support_access_requests_made: [Trigger.SupportAccessRequest.t()],
          support_access_requests_approved: [Trigger.SupportAccessRequest.t()],
          customer_queries: [Trigger.CustomerQuery.t()],
          metrics_dashboards: [Trigger.MetricsDashboard.t()],
          platform_notifications: [Trigger.PlatformNotification.t()],
          platform_notification_interactions: [Trigger.PlatformNotificationInteraction.t()],
          environment_variable_ignores: [Trigger.EnvironmentVariableIgnore.t()],
          mcp_tool_policies: [Trigger.McpToolPolicy.t()],
          mcp_policies_updated: [Trigger.McpOrganizationPolicy.t()],
          mcp_client_blocks: [Trigger.McpClientBlock.t()],
          mcp_client_blocks_made: [Trigger.McpClientBlock.t()]
        }

  schema "User" do
    field(:id, :string, primary_key: true)
    field(:email, :string)
    # Address awaiting confirmation; becomes `email` only after a link sent to it is opened
    field(:pending_email, :string, source: :pendingEmail)
    field(:authentication_method, Ecto.Enum, values: [:GITHUB, :MAGIC_LINK, :GOOGLE, :SSO], source: :authenticationMethod)
    field(:authentication_profile, Trigger.PrismaJson, source: :authenticationProfile)
    field(:authentication_extra_params, Trigger.PrismaJson, source: :authenticationExtraParams)
    field(:auth_identifier, :string, source: :authIdentifier)
    field(:display_name, :string, source: :displayName)
    field(:name, :string)
    field(:avatar_url, :string, source: :avatarUrl)
    field(:admin, :boolean, default: false)
    # Preferences for the dashboard
    field(:dashboard_preferences, Trigger.PrismaJson, source: :dashboardPreferences)
    # @deprecated
    field(:is_on_cloud_waitlist, :boolean, default: false, source: :isOnCloudWaitlist)
    # @deprecated
    field(:feature_cloud, :boolean, default: false, source: :featureCloud)
    # @deprecated
    field(:is_on_hosted_repo_waitlist, :boolean, default: false, source: :isOnHostedRepoWaitlist)
    field(:marketing_emails, :boolean, default: true, source: :marketingEmails)
    field(:confirmed_basic_details, :boolean, default: false, source: :confirmedBasicDetails)
    field(:referral_source, :string, source: :referralSource)
    field(:onboarding_data, Trigger.PrismaJson, source: :onboardingData)
    field(:mfa_enabled_at, Trigger.PrismaDateTime, source: :mfaEnabledAt)
    # Hash of the last used code to prevent replay attacks
    field(:mfa_last_used_code, :string, source: :mfaLastUsedCode)
    # Maximum session lifetime in seconds for this user. Default = 1 year (Gregorian).
    # May be further restricted by Organization.maxSessionDuration on any of the user's orgs.
    field(:session_duration, :integer, default: 31556952, source: :sessionDuration)
    # Absolute timestamp at which the user's current session must end. Written
    # at login (and any time the effective duration is recomputed) and shortened
    # when an admin lowers an org cap. Read on requireUser / getUser; null is
    # treated as "no enforced deadline" (legacy sessions from before this
    # shipped). Read-on-demand has zero per-request DB cost — the value
    # piggybacks on the User fetch that requireUser already does.
    field(:next_session_end, Trigger.PrismaDateTime, source: :nextSessionEnd)
    # Sessions issued before this are ended, except the one that set it.
    field(:sessions_valid_after, Trigger.PrismaDateTime, source: :sessionsValidAfter)
    # Issue times of sessions that were signed out.
    field(:revoked_sessions, {:array, Trigger.PrismaDateTime}, source: :revokedSessions)
    field(:mfa_secret_reference_id, :string, source: :mfaSecretReferenceId)
    field(:invitation_code_id, :string, source: :invitationCodeId)
    belongs_to(:mfa_secret_reference, Trigger.SecretReference, foreign_key: :mfa_secret_reference_id, define_field: false, type: :string)
    belongs_to(:invitation_code, Trigger.InvitationCode, foreign_key: :invitation_code_id, define_field: false, type: :string)
    has_many(:org_memberships, Trigger.OrgMember, foreign_key: :user_id, references: :id)
    has_many(:sent_invites, Trigger.OrgMemberInvite, foreign_key: :inviter_id, references: :id)
    has_many(:personal_access_tokens, Trigger.PersonalAccessToken, foreign_key: :user_id, references: :id)
    has_many(:created_api_keys, Trigger.ApiKey, foreign_key: :created_by_user_id, references: :id)
    has_many(:deployments, Trigger.WorkerDeployment, foreign_key: :triggered_by_id, references: :id)
    has_many(:backup_codes, Trigger.MfaBackupCode, foreign_key: :user_id, references: :id)
    has_many(:bulk_actions, Trigger.BulkActionGroup, foreign_key: :user_id, references: :id)
    has_many(:impersonations_performed, Trigger.ImpersonationAuditLog, foreign_key: :admin_id, references: :id)
    has_many(:impersonations_received, Trigger.ImpersonationAuditLog, foreign_key: :target_id, references: :id)
    has_many(:support_access_requests_made, Trigger.SupportAccessRequest, foreign_key: :requested_by_id, references: :id)
    has_many(:support_access_requests_approved, Trigger.SupportAccessRequest, foreign_key: :approved_by_id, references: :id)
    has_many(:customer_queries, Trigger.CustomerQuery, foreign_key: :user_id, references: :id)
    has_many(:metrics_dashboards, Trigger.MetricsDashboard, foreign_key: :owner_id, references: :id)
    has_many(:platform_notifications, Trigger.PlatformNotification, foreign_key: :user_id, references: :id)
    has_many(:platform_notification_interactions, Trigger.PlatformNotificationInteraction, foreign_key: :user_id, references: :id)
    has_many(:environment_variable_ignores, Trigger.EnvironmentVariableIgnore, foreign_key: :created_by_id, references: :id)
    has_many(:mcp_tool_policies, Trigger.McpToolPolicy, foreign_key: :updated_by_id, references: :id)
    has_many(:mcp_policies_updated, Trigger.McpOrganizationPolicy, foreign_key: :updated_by_id, references: :id)
    has_many(:mcp_client_blocks, Trigger.McpClientBlock, foreign_key: :user_id, references: :id)
    has_many(:mcp_client_blocks_made, Trigger.McpClientBlock, foreign_key: :blocked_by_id, references: :id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end