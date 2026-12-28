#nullable enable

using System;
using System.Collections.Generic;
using System.Numerics;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Metadata.Conventions;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;
using Microsoft.EntityFrameworkCore.ValueGeneration;
using Npgsql;
using Npgsql.EntityFrameworkCore.PostgreSQL.Infrastructure;
using Npgsql.Internal;
using Npgsql.Internal.Postgres;
using Visus.Cuid;

namespace Langfuse.Models;

public partial class LangfuseContext : DbContext
{
    public LangfuseContext(DbContextOptions<LangfuseContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Account> Accounts { get; set; }

    public virtual DbSet<Session> Sessions { get; set; }

    public virtual DbSet<User> Users { get; set; }

    public virtual DbSet<VerificationToken> VerificationTokens { get; set; }

    public virtual DbSet<Organization> Organizations { get; set; }

    public virtual DbSet<Project> Projects { get; set; }

    public virtual DbSet<ApiKey> ApiKeys { get; set; }

    public virtual DbSet<RoleAssignment> RoleAssignments { get; set; }

    public virtual DbSet<GatewayConfig> GatewayConfigs { get; set; }

    public virtual DbSet<GatewayAiConnection> GatewayAiConnections { get; set; }

    public virtual DbSet<GatewayApiKeyAssociation> GatewayApiKeyAssociations { get; set; }

    public virtual DbSet<GatewaySpendLimit> GatewaySpendLimits { get; set; }

    public virtual DbSet<GatewaySpendLimitAlert> GatewaySpendLimitAlerts { get; set; }

    public virtual DbSet<GatewayGuardrail> GatewayGuardrails { get; set; }

    public virtual DbSet<GatewayGuardrailAssignment> GatewayGuardrailAssignments { get; set; }

    public virtual DbSet<GatewayPolicy> GatewayPolicies { get; set; }

    public virtual DbSet<GatewayPolicyAssignment> GatewayPolicyAssignments { get; set; }

    public virtual DbSet<GatewayVirtualModel> GatewayVirtualModels { get; set; }

    public virtual DbSet<GatewayMcpServer> GatewayMcpServers { get; set; }

    public virtual DbSet<GatewayMcpUserCredential> GatewayMcpUserCredentials { get; set; }

    public virtual DbSet<HaloAutomation> HaloAutomations { get; set; }

    public virtual DbSet<HaloAutomationTrigger> HaloAutomationTriggers { get; set; }

    public virtual DbSet<HaloAutomationRun> HaloAutomationRuns { get; set; }

    public virtual DbSet<InAppAgentConversation> InAppAgentConversations { get; set; }

    public virtual DbSet<InAppAgentEvent> InAppAgentEvents { get; set; }

    public virtual DbSet<InAppAgentRun> InAppAgentRuns { get; set; }

    public virtual DbSet<InAppAgentPendingToolApproval> InAppAgentPendingToolApprovals { get; set; }

    public virtual DbSet<BackgroundMigration> BackgroundMigrations { get; set; }

    public virtual DbSet<LlmApiKeys> LlmApiKeys { get; set; }

    public virtual DbSet<OrganizationMembership> OrganizationMemberships { get; set; }

    public virtual DbSet<Group> Groups { get; set; }

    public virtual DbSet<GroupMembership> GroupMemberships { get; set; }

    public virtual DbSet<ProjectMembership> ProjectMemberships { get; set; }

    public virtual DbSet<MembershipInvitation> MembershipInvitations { get; set; }

    public virtual DbSet<TraceSession> TraceSessions { get; set; }

    public virtual DbSet<ScoreConfig> ScoreConfigs { get; set; }

    public virtual DbSet<AnnotationQueue> AnnotationQueues { get; set; }

    public virtual DbSet<AnnotationQueueItem> AnnotationQueueItems { get; set; }

    public virtual DbSet<AnnotationQueueAssignment> AnnotationQueueAssignments { get; set; }

    public virtual DbSet<CronJobs> CronJobs { get; set; }

    public virtual DbSet<Dataset> Datasets { get; set; }

    public virtual DbSet<DatasetItem> DatasetItems { get; set; }

    public virtual DbSet<DatasetRuns> DatasetRuns { get; set; }

    public virtual DbSet<Comment> Comments { get; set; }

    public virtual DbSet<CommentReaction> CommentReactions { get; set; }

    public virtual DbSet<NotificationPreference> NotificationPreferences { get; set; }

    public virtual DbSet<Prompt> Prompts { get; set; }

    public virtual DbSet<PromptDependency> PromptDependencies { get; set; }

    public virtual DbSet<PromptProtectedLabels> PromptProtectedLabels { get; set; }

    public virtual DbSet<Skill> Skills { get; set; }

    public virtual DbSet<SkillFile> SkillFiles { get; set; }

    public virtual DbSet<SkillBlob> SkillBlobs { get; set; }

    public virtual DbSet<Model> Models { get; set; }

    public virtual DbSet<Price> Prices { get; set; }

    public virtual DbSet<PricingTier> PricingTiers { get; set; }

    public virtual DbSet<AuditLog> AuditLogs { get; set; }

    public virtual DbSet<AuditLogStaging> AuditLogStagings { get; set; }

    public virtual DbSet<EvalTemplate> EvalTemplates { get; set; }

    public virtual DbSet<Evaluator> Evaluators { get; set; }

    public virtual DbSet<FacetEvaluatorOutputConfig> FacetEvaluatorOutputConfigs { get; set; }

    public virtual DbSet<EvaluatorVersion> EvaluatorVersions { get; set; }

    public virtual DbSet<JobConfiguration> JobConfigurations { get; set; }

    public virtual DbSet<EvaluationRule> EvaluationRules { get; set; }

    public virtual DbSet<TracingReadinessSettings> TracingReadinessSettings { get; set; }

    public virtual DbSet<EvaluationRuleEvaluatorAssignment> EvaluationRuleEvaluatorAssignments { get; set; }

    public virtual DbSet<JobExecution> JobExecutions { get; set; }

    public virtual DbSet<DefaultLlmModel> DefaultLlmModels { get; set; }

    public virtual DbSet<TopicConfig> TopicConfigs { get; set; }

    public virtual DbSet<SsoConfig> SsoConfigs { get; set; }

    public virtual DbSet<VerifiedDomain> VerifiedDomains { get; set; }

    public virtual DbSet<PosthogIntegration> PosthogIntegrations { get; set; }

    public virtual DbSet<MixpanelIntegration> MixpanelIntegrations { get; set; }

    public virtual DbSet<BlobStorageIntegration> BlobStorageIntegrations { get; set; }

    public virtual DbSet<ExternalMediaStorageIntegration> ExternalMediaStorageIntegrations { get; set; }

    public virtual DbSet<WebCalloutEndpoint> WebCalloutEndpoints { get; set; }

    public virtual DbSet<BatchExport> BatchExports { get; set; }

    public virtual DbSet<BatchAction> BatchActions { get; set; }

    public virtual DbSet<Media> Media { get; set; }

    public virtual DbSet<TraceMedia> TraceMedia { get; set; }

    public virtual DbSet<ObservationMedia> ObservationMedia { get; set; }

    public virtual DbSet<DatasetItemMedia> DatasetItemMedia { get; set; }

    public virtual DbSet<BillingMeterBackup> BillingMeterBackups { get; set; }

    public virtual DbSet<LlmSchema> LlmSchemas { get; set; }

    public virtual DbSet<LlmTool> LlmTools { get; set; }

    public virtual DbSet<Dashboard> Dashboards { get; set; }

    public virtual DbSet<DashboardWidget> DashboardWidgets { get; set; }

    public virtual DbSet<TableViewPreset> TableViewPresets { get; set; }

    public virtual DbSet<SessionView> SessionViews { get; set; }

    public virtual DbSet<SessionViewPinOverride> SessionViewPinOverrides { get; set; }

    public virtual DbSet<DefaultView> DefaultViews { get; set; }

    public virtual DbSet<Action> Actions { get; set; }

    public virtual DbSet<Trigger> Triggers { get; set; }

    public virtual DbSet<Automation> Automations { get; set; }

    public virtual DbSet<AutomationExecution> AutomationExecutions { get; set; }

    public virtual DbSet<Monitor> Monitors { get; set; }

    public virtual DbSet<SlackIntegration> SlackIntegrations { get; set; }

    public virtual DbSet<PendingDeletion> PendingDeletions { get; set; }

    public virtual DbSet<Survey> Surveys { get; set; }

    public virtual DbSet<CloudSpendAlert> CloudSpendAlerts { get; set; }

    public virtual DbSet<TopicClusteringRun> TopicClusteringRuns { get; set; }

    public virtual DbSet<EncryptionKey> EncryptionKeys { get; set; }

    public virtual DbSet<Report> Reports { get; set; }

    public virtual DbSet<ReportVersion> ReportVersions { get; set; }

    public virtual DbSet<ReportVersionDocument> ReportVersionDocuments { get; set; }

    public static void MapEnums(NpgsqlDbContextOptionsBuilder npgsql)
    {
        npgsql.MapEnum<ApiKeyScope>("ApiKeyScope");
        npgsql.MapEnum<SystemRole>("SystemRole");
        npgsql.MapEnum<GatewayIngestionMode>("GatewayIngestionMode");
        npgsql.MapEnum<GatewayProvider>("GatewayProvider");
        npgsql.MapEnum<GatewayConnectionStatus>("GatewayConnectionStatus");
        npgsql.MapEnum<GatewaySpendLimitScope>("GatewaySpendLimitScope");
        npgsql.MapEnum<GatewaySpendLimitInterval>("GatewaySpendLimitInterval");
        npgsql.MapEnum<GatewaySpendLimitAlertType>("GatewaySpendLimitAlertType");
        npgsql.MapEnum<GatewayGuardrailType>("GatewayGuardrailType");
        npgsql.MapEnum<GatewayGuardrailAction>("GatewayGuardrailAction");
        npgsql.MapEnum<GatewayGuardrailScope>("GatewayGuardrailScope");
        npgsql.MapEnum<GatewayGuardrailTarget>("GatewayGuardrailTarget");
        npgsql.MapEnum<GatewayGuardrailAssignmentScope>("GatewayGuardrailAssignmentScope");
        npgsql.MapEnum<GatewayModelAccessAssignmentScope>("GatewayModelAccessAssignmentScope");
        npgsql.MapEnum<GatewayReasoningLevel>("GatewayReasoningLevel");
        npgsql.MapEnum<GatewayPolicyType>("GatewayPolicyType");
        npgsql.MapEnum<GatewayPolicyAssignmentScope>("GatewayPolicyAssignmentScope");
        npgsql.MapEnum<GatewayMcpAuthType>("GatewayMcpAuthType");
        npgsql.MapEnum<GatewayMcpCapability>("GatewayMcpCapability");
        npgsql.MapEnum<GatewayMcpServerType>("GatewayMcpServerType");
        npgsql.MapEnum<InAppAgentConversationVisibilityScope>("InAppAgentConversationVisibilityScope");
        npgsql.MapEnum<HaloAutomationTriggerType>("HaloAutomationTriggerType");
        npgsql.MapEnum<GroupSource>("GroupSource");
        npgsql.MapEnum<Role>("Role");
        npgsql.MapEnum<ScoreConfigDataType>("ScoreConfigDataType");
        npgsql.MapEnum<AnnotationQueueStatus>("AnnotationQueueStatus");
        npgsql.MapEnum<AnnotationQueueObjectType>("AnnotationQueueObjectType");
        npgsql.MapEnum<DatasetStatus>("DatasetStatus");
        npgsql.MapEnum<CommentObjectType>("CommentObjectType");
        npgsql.MapEnum<NotificationChannel>("NotificationChannel");
        npgsql.MapEnum<NotificationType>("NotificationType");
        npgsql.MapEnum<ModelScope>("ModelScope");
        npgsql.MapEnum<AuditLogRecordType>("AuditLogRecordType");
        npgsql.MapEnum<EvalTemplateType>("EvalTemplateType");
        npgsql.MapEnum<EvalTemplateSourceCodeLanguage>("EvalTemplateSourceCodeLanguage");
        npgsql.MapEnum<EvaluatorSourceCodeLanguage>("EvaluatorSourceCodeLanguage");
        npgsql.MapEnum<JobType>("JobType");
        npgsql.MapEnum<JobConfigState>("JobConfigState");
        npgsql.MapEnum<EvaluatorBlockReason>("EvaluatorBlockReason");
        npgsql.MapEnum<JobExecutionStatus>("JobExecutionStatus");
        npgsql.MapEnum<BlobStorageIntegrationFileType>("BlobStorageIntegrationFileType");
        npgsql.MapEnum<BlobStorageIntegrationType>("BlobStorageIntegrationType");
        npgsql.MapEnum<ExternalMediaStorageIntegrationType>("ExternalMediaStorageIntegrationType");
        npgsql.MapEnum<StorageIntegrationAuthType>("StorageIntegrationAuthType");
        npgsql.MapEnum<BlobStorageIntegrationScope>("BlobStorageIntegrationScope");
        npgsql.MapEnum<BlobStorageExportMode>("BlobStorageExportMode");
        npgsql.MapEnum<AnalyticsIntegrationExportSource>("AnalyticsIntegrationExportSource");
        npgsql.MapEnum<MediaAssociationOrigin>("MediaAssociationOrigin");
        npgsql.MapEnum<DashboardWidgetViews>("DashboardWidgetViews");
        npgsql.MapEnum<DashboardWidgetChartType>("DashboardWidgetChartType");
        npgsql.MapEnum<SessionViewMode>("SessionViewMode");
        npgsql.MapEnum<SessionUnmatchedTraces>("SessionUnmatchedTraces");
        npgsql.MapEnum<SessionViewOwnership>("SessionViewOwnership");
        npgsql.MapEnum<ActionType>("ActionType");
        npgsql.MapEnum<ActionExecutionStatus>("ActionExecutionStatus");
        npgsql.MapEnum<MonitorThresholdOperator>("MonitorThresholdOperator");
        npgsql.MapEnum<MonitorView>("MonitorView");
        npgsql.MapEnum<MonitorSeverity>("MonitorSeverity");
        npgsql.MapEnum<MonitorStatus>("MonitorStatus");
        npgsql.MapEnum<SurveyName>("SurveyName");
        npgsql.MapEnum<EncryptionKeyStatus>("EncryptionKeyStatus");
        npgsql.MapEnum<ReportVisibility>("report_visibility");
        // Reads a numeric of more than 28 decimal places, such as numeric(65,30), into a decimal.
        // An NpgsqlDataSource passed to UseNpgsql is given the converter by the other MapEnums.
        foreach (var extension in ((IRelationalDbContextOptionsBuilderInfrastructure)npgsql).OptionsBuilder.Options.Extensions)
        {
            if (extension is RelationalOptionsExtension { ConnectionString: not null })
            {
                npgsql.ConfigureDataSource(dataSource =>
                {
#pragma warning disable NPG9001
                    dataSource.AddTypeInfoResolverFactory(new WideNumericResolverFactory());
#pragma warning restore NPG9001
                });
            }
        }
    }

    public static void MapEnums(NpgsqlDataSourceBuilder dataSource)
    {
        dataSource.MapEnum<ApiKeyScope>("ApiKeyScope");
        dataSource.MapEnum<SystemRole>("SystemRole");
        dataSource.MapEnum<GatewayIngestionMode>("GatewayIngestionMode");
        dataSource.MapEnum<GatewayProvider>("GatewayProvider");
        dataSource.MapEnum<GatewayConnectionStatus>("GatewayConnectionStatus");
        dataSource.MapEnum<GatewaySpendLimitScope>("GatewaySpendLimitScope");
        dataSource.MapEnum<GatewaySpendLimitInterval>("GatewaySpendLimitInterval");
        dataSource.MapEnum<GatewaySpendLimitAlertType>("GatewaySpendLimitAlertType");
        dataSource.MapEnum<GatewayGuardrailType>("GatewayGuardrailType");
        dataSource.MapEnum<GatewayGuardrailAction>("GatewayGuardrailAction");
        dataSource.MapEnum<GatewayGuardrailScope>("GatewayGuardrailScope");
        dataSource.MapEnum<GatewayGuardrailTarget>("GatewayGuardrailTarget");
        dataSource.MapEnum<GatewayGuardrailAssignmentScope>("GatewayGuardrailAssignmentScope");
        dataSource.MapEnum<GatewayModelAccessAssignmentScope>("GatewayModelAccessAssignmentScope");
        dataSource.MapEnum<GatewayReasoningLevel>("GatewayReasoningLevel");
        dataSource.MapEnum<GatewayPolicyType>("GatewayPolicyType");
        dataSource.MapEnum<GatewayPolicyAssignmentScope>("GatewayPolicyAssignmentScope");
        dataSource.MapEnum<GatewayMcpAuthType>("GatewayMcpAuthType");
        dataSource.MapEnum<GatewayMcpCapability>("GatewayMcpCapability");
        dataSource.MapEnum<GatewayMcpServerType>("GatewayMcpServerType");
        dataSource.MapEnum<InAppAgentConversationVisibilityScope>("InAppAgentConversationVisibilityScope");
        dataSource.MapEnum<HaloAutomationTriggerType>("HaloAutomationTriggerType");
        dataSource.MapEnum<GroupSource>("GroupSource");
        dataSource.MapEnum<Role>("Role");
        dataSource.MapEnum<ScoreConfigDataType>("ScoreConfigDataType");
        dataSource.MapEnum<AnnotationQueueStatus>("AnnotationQueueStatus");
        dataSource.MapEnum<AnnotationQueueObjectType>("AnnotationQueueObjectType");
        dataSource.MapEnum<DatasetStatus>("DatasetStatus");
        dataSource.MapEnum<CommentObjectType>("CommentObjectType");
        dataSource.MapEnum<NotificationChannel>("NotificationChannel");
        dataSource.MapEnum<NotificationType>("NotificationType");
        dataSource.MapEnum<ModelScope>("ModelScope");
        dataSource.MapEnum<AuditLogRecordType>("AuditLogRecordType");
        dataSource.MapEnum<EvalTemplateType>("EvalTemplateType");
        dataSource.MapEnum<EvalTemplateSourceCodeLanguage>("EvalTemplateSourceCodeLanguage");
        dataSource.MapEnum<EvaluatorSourceCodeLanguage>("EvaluatorSourceCodeLanguage");
        dataSource.MapEnum<JobType>("JobType");
        dataSource.MapEnum<JobConfigState>("JobConfigState");
        dataSource.MapEnum<EvaluatorBlockReason>("EvaluatorBlockReason");
        dataSource.MapEnum<JobExecutionStatus>("JobExecutionStatus");
        dataSource.MapEnum<BlobStorageIntegrationFileType>("BlobStorageIntegrationFileType");
        dataSource.MapEnum<BlobStorageIntegrationType>("BlobStorageIntegrationType");
        dataSource.MapEnum<ExternalMediaStorageIntegrationType>("ExternalMediaStorageIntegrationType");
        dataSource.MapEnum<StorageIntegrationAuthType>("StorageIntegrationAuthType");
        dataSource.MapEnum<BlobStorageIntegrationScope>("BlobStorageIntegrationScope");
        dataSource.MapEnum<BlobStorageExportMode>("BlobStorageExportMode");
        dataSource.MapEnum<AnalyticsIntegrationExportSource>("AnalyticsIntegrationExportSource");
        dataSource.MapEnum<MediaAssociationOrigin>("MediaAssociationOrigin");
        dataSource.MapEnum<DashboardWidgetViews>("DashboardWidgetViews");
        dataSource.MapEnum<DashboardWidgetChartType>("DashboardWidgetChartType");
        dataSource.MapEnum<SessionViewMode>("SessionViewMode");
        dataSource.MapEnum<SessionUnmatchedTraces>("SessionUnmatchedTraces");
        dataSource.MapEnum<SessionViewOwnership>("SessionViewOwnership");
        dataSource.MapEnum<ActionType>("ActionType");
        dataSource.MapEnum<ActionExecutionStatus>("ActionExecutionStatus");
        dataSource.MapEnum<MonitorThresholdOperator>("MonitorThresholdOperator");
        dataSource.MapEnum<MonitorView>("MonitorView");
        dataSource.MapEnum<MonitorSeverity>("MonitorSeverity");
        dataSource.MapEnum<MonitorStatus>("MonitorStatus");
        dataSource.MapEnum<SurveyName>("SurveyName");
        dataSource.MapEnum<EncryptionKeyStatus>("EncryptionKeyStatus");
        dataSource.MapEnum<ReportVisibility>("report_visibility");
        // Reads a numeric of more than 28 decimal places, such as numeric(65,30), into a decimal.
#pragma warning disable NPG9001
        dataSource.AddTypeInfoResolverFactory(new WideNumericResolverFactory());
#pragma warning restore NPG9001
    }

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        configurationBuilder.Conventions.Remove<ForeignKeyIndexConvention>();
        ConfigureConventionsPartial(configurationBuilder);
    }

    partial void ConfigureConventionsPartial(ModelConfigurationBuilder configurationBuilder);

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasPostgresEnum<ApiKeyScope>(name: "ApiKeyScope");
        modelBuilder.HasPostgresEnum<SystemRole>(name: "SystemRole");
        modelBuilder.HasPostgresEnum<GatewayIngestionMode>(name: "GatewayIngestionMode");
        modelBuilder.HasPostgresEnum<GatewayProvider>(name: "GatewayProvider");
        modelBuilder.HasPostgresEnum<GatewayConnectionStatus>(name: "GatewayConnectionStatus");
        modelBuilder.HasPostgresEnum<GatewaySpendLimitScope>(name: "GatewaySpendLimitScope");
        modelBuilder.HasPostgresEnum<GatewaySpendLimitInterval>(name: "GatewaySpendLimitInterval");
        modelBuilder.HasPostgresEnum<GatewaySpendLimitAlertType>(name: "GatewaySpendLimitAlertType");
        modelBuilder.HasPostgresEnum<GatewayGuardrailType>(name: "GatewayGuardrailType");
        modelBuilder.HasPostgresEnum<GatewayGuardrailAction>(name: "GatewayGuardrailAction");
        modelBuilder.HasPostgresEnum<GatewayGuardrailScope>(name: "GatewayGuardrailScope");
        modelBuilder.HasPostgresEnum<GatewayGuardrailTarget>(name: "GatewayGuardrailTarget");
        modelBuilder.HasPostgresEnum<GatewayGuardrailAssignmentScope>(name: "GatewayGuardrailAssignmentScope");
        modelBuilder.HasPostgresEnum<GatewayModelAccessAssignmentScope>(name: "GatewayModelAccessAssignmentScope");
        modelBuilder.HasPostgresEnum<GatewayReasoningLevel>(name: "GatewayReasoningLevel");
        modelBuilder.HasPostgresEnum<GatewayPolicyType>(name: "GatewayPolicyType");
        modelBuilder.HasPostgresEnum<GatewayPolicyAssignmentScope>(name: "GatewayPolicyAssignmentScope");
        modelBuilder.HasPostgresEnum<GatewayMcpAuthType>(name: "GatewayMcpAuthType");
        modelBuilder.HasPostgresEnum<GatewayMcpCapability>(name: "GatewayMcpCapability");
        modelBuilder.HasPostgresEnum<GatewayMcpServerType>(name: "GatewayMcpServerType");
        modelBuilder.HasPostgresEnum<InAppAgentConversationVisibilityScope>(name: "InAppAgentConversationVisibilityScope");
        modelBuilder.HasPostgresEnum<HaloAutomationTriggerType>(name: "HaloAutomationTriggerType");
        modelBuilder.HasPostgresEnum<GroupSource>(name: "GroupSource");
        modelBuilder.HasPostgresEnum<Role>(name: "Role");
        modelBuilder.HasPostgresEnum<ScoreConfigDataType>(name: "ScoreConfigDataType");
        modelBuilder.HasPostgresEnum<AnnotationQueueStatus>(name: "AnnotationQueueStatus");
        modelBuilder.HasPostgresEnum<AnnotationQueueObjectType>(name: "AnnotationQueueObjectType");
        modelBuilder.HasPostgresEnum<DatasetStatus>(name: "DatasetStatus");
        modelBuilder.HasPostgresEnum<CommentObjectType>(name: "CommentObjectType");
        modelBuilder.HasPostgresEnum<NotificationChannel>(name: "NotificationChannel");
        modelBuilder.HasPostgresEnum<NotificationType>(name: "NotificationType");
        modelBuilder.HasPostgresEnum<ModelScope>(name: "ModelScope");
        modelBuilder.HasPostgresEnum<AuditLogRecordType>(name: "AuditLogRecordType");
        modelBuilder.HasPostgresEnum<EvalTemplateType>(name: "EvalTemplateType");
        modelBuilder.HasPostgresEnum<EvalTemplateSourceCodeLanguage>(name: "EvalTemplateSourceCodeLanguage");
        modelBuilder.HasPostgresEnum<EvaluatorSourceCodeLanguage>(name: "EvaluatorSourceCodeLanguage");
        modelBuilder.HasPostgresEnum<JobType>(name: "JobType");
        modelBuilder.HasPostgresEnum<JobConfigState>(name: "JobConfigState");
        modelBuilder.HasPostgresEnum<EvaluatorBlockReason>(name: "EvaluatorBlockReason");
        modelBuilder.HasPostgresEnum<JobExecutionStatus>(name: "JobExecutionStatus");
        modelBuilder.HasPostgresEnum<BlobStorageIntegrationFileType>(name: "BlobStorageIntegrationFileType");
        modelBuilder.HasPostgresEnum<BlobStorageIntegrationType>(name: "BlobStorageIntegrationType");
        modelBuilder.HasPostgresEnum<ExternalMediaStorageIntegrationType>(name: "ExternalMediaStorageIntegrationType");
        modelBuilder.HasPostgresEnum<StorageIntegrationAuthType>(name: "StorageIntegrationAuthType");
        modelBuilder.HasPostgresEnum<BlobStorageIntegrationScope>(name: "BlobStorageIntegrationScope");
        modelBuilder.HasPostgresEnum<BlobStorageExportMode>(name: "BlobStorageExportMode");
        modelBuilder.HasPostgresEnum<AnalyticsIntegrationExportSource>(name: "AnalyticsIntegrationExportSource");
        modelBuilder.HasPostgresEnum<MediaAssociationOrigin>(name: "MediaAssociationOrigin");
        modelBuilder.HasPostgresEnum<DashboardWidgetViews>(name: "DashboardWidgetViews");
        modelBuilder.HasPostgresEnum<DashboardWidgetChartType>(name: "DashboardWidgetChartType");
        modelBuilder.HasPostgresEnum<SessionViewMode>(name: "SessionViewMode");
        modelBuilder.HasPostgresEnum<SessionUnmatchedTraces>(name: "SessionUnmatchedTraces");
        modelBuilder.HasPostgresEnum<SessionViewOwnership>(name: "SessionViewOwnership");
        modelBuilder.HasPostgresEnum<ActionType>(name: "ActionType");
        modelBuilder.HasPostgresEnum<ActionExecutionStatus>(name: "ActionExecutionStatus");
        modelBuilder.HasPostgresEnum<MonitorThresholdOperator>(name: "MonitorThresholdOperator");
        modelBuilder.HasPostgresEnum<MonitorView>(name: "MonitorView");
        modelBuilder.HasPostgresEnum<MonitorSeverity>(name: "MonitorSeverity");
        modelBuilder.HasPostgresEnum<MonitorStatus>(name: "MonitorStatus");
        modelBuilder.HasPostgresEnum<SurveyName>(name: "SurveyName");
        modelBuilder.HasPostgresEnum<EncryptionKeyStatus>(name: "EncryptionKeyStatus");
        modelBuilder.HasPostgresEnum<ReportVisibility>(name: "report_visibility");

        modelBuilder.Entity<Account>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("Account_pkey");

            entity.ToTable("Account");

            entity.HasIndex(e => e.UserId, "Account_user_id_idx");

            entity.HasIndex(e => new { e.Provider, e.ProviderAccountId }, "Account_provider_providerAccountId_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.ProviderAccountId).HasColumnName("providerAccountId");
            entity.Property(e => e.RefreshToken).HasColumnName("refresh_token");
            entity.Property(e => e.AccessToken).HasColumnName("access_token");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.ExpiresIn).HasColumnName("expires_in");
            entity.Property(e => e.ExtExpiresIn).HasColumnName("ext_expires_in");
            entity.Property(e => e.TokenType).HasColumnName("token_type");
            entity.Property(e => e.Scope).HasColumnName("scope");
            entity.Property(e => e.IdToken).HasColumnName("id_token");
            entity.Property(e => e.SessionState).HasColumnName("session_state");
            entity.Property(e => e.RefreshTokenExpiresIn).HasColumnName("refresh_token_expires_in");
            entity.Property(e => e.CreatedAt).HasColumnName("created_at");

            entity.HasOne(d => d.User).WithMany(p => p.Accounts)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("Account_user_id_fkey");
        });

        modelBuilder.Entity<Session>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("Session_pkey");

            entity.ToTable("Session");

            entity.HasIndex(e => e.SessionToken, "Session_session_token_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.SessionToken).HasColumnName("session_token");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Expires)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires");

            entity.HasOne(d => d.User).WithMany(p => p.Sessions)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("Session_user_id_fkey");
        });

        modelBuilder.Entity<User>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("users_pkey");

            entity.ToTable("users");

            entity.HasIndex(e => e.Email, "users_email_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Email).HasColumnName("email");
            entity.Property(e => e.EmailVerified)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("email_verified");
            entity.Property(e => e.Password).HasColumnName("password");
            entity.Property(e => e.SessionsExpiredAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("sessions_expired_at");
            entity.Property(e => e.Image).HasColumnName("image");
            entity.Property(e => e.Admin)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("admin");
            entity.Property(e => e.V4BetaEnabled)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("v4_beta_enabled");
            entity.Property(e => e.SupportAccess)
                .HasColumnType("jsonb")
                .HasColumnName("support_access");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.FeatureFlags)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("feature_flags");
        });

        modelBuilder.Entity<VerificationToken>(entity =>
        {
            entity.HasKey(e => e.Token).HasName("verification_tokens_token_key");

            entity.ToTable("verification_tokens");

            entity.HasIndex(e => new { e.Identifier, e.Token }, "verification_tokens_identifier_token_key").IsUnique();

            entity.Property(e => e.Identifier).HasColumnName("identifier");
            entity.Property(e => e.Token).HasColumnName("token");
            entity.Property(e => e.Expires)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires");
        });

        modelBuilder.Entity<Organization>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("organizations_pkey");

            entity.ToTable("organizations");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CloudConfig)
                .HasColumnType("jsonb")
                .HasColumnName("cloud_config");
            entity.Property(e => e.Metadata)
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.CloudBillingCycleAnchor)
                .ValueGeneratedNever()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("cloud_billing_cycle_anchor");
            entity.Property(e => e.CloudBillingCycleUpdatedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("cloud_billing_cycle_updated_at");
            entity.Property(e => e.CloudCurrentCycleUsage).HasColumnName("cloud_current_cycle_usage");
            entity.Property(e => e.CloudFreeTierUsageThresholdState).HasColumnName("cloud_free_tier_usage_threshold_state");
            entity.Property(e => e.AiFeaturesEnabled)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("ai_features_enabled");
            entity.Property(e => e.AiTelemetryEnabled)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("ai_telemetry_enabled");
            entity.Property(e => e.AccessAuditLogEnabled)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("access_audit_log_enabled");
            entity.Property(e => e.PublicSharingDisabled)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("public_sharing_disabled");
            entity.Property(e => e.FeatureFlagOrgDefaults)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("feature_flag_org_defaults");
            entity.Property(e => e.SfdcOrgId).HasColumnName("sfdc_org_id");
        });

        modelBuilder.Entity<Project>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("projects_pkey");

            entity.ToTable("projects");

            entity.HasIndex(e => e.OrgId, "projects_org_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.DeletedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("deleted_at");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.RetentionDays).HasColumnName("retention_days");
            entity.Property(e => e.HasTraces)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("has_traces");
            entity.Property(e => e.Metadata)
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.HomeDashboardId).HasColumnName("home_dashboard_id");

            entity.HasOne(d => d.HomeDashboard).WithMany(p => p.HomeDashboardProjects)
                .HasForeignKey(d => d.HomeDashboardId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("projects_home_dashboard_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.Projects)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("projects_org_id_fkey");
        });

        modelBuilder.Entity<ApiKey>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("api_keys_pkey");

            entity.ToTable("api_keys");

            entity.HasIndex(e => e.Id, "api_keys_id_key").IsUnique();

            entity.HasIndex(e => e.PublicKey, "api_keys_public_key_key").IsUnique();

            entity.HasIndex(e => e.HashedSecretKey, "api_keys_hashed_secret_key_key").IsUnique();

            entity.HasIndex(e => e.FastHashedSecretKey, "api_keys_fast_hashed_secret_key_key").IsUnique();

            entity.HasIndex(e => e.OrgId, "api_keys_organization_id_idx");

            entity.HasIndex(e => e.ProjectId, "api_keys_project_id_idx");

            entity.HasIndex(e => e.CreatedByApiKeyId, "api_keys_created_by_api_key_id_idx");

            entity.HasIndex(e => new { e.UserId, e.OrgId }, "api_keys_user_id_organization_id_idx");

            entity.HasIndex(e => e.PublicKey, "api_keys_public_key_idx");

            entity.HasIndex(e => e.HashedSecretKey, "api_keys_hashed_secret_key_idx");

            entity.HasIndex(e => e.FastHashedSecretKey, "api_keys_fast_hashed_secret_key_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.Note).HasColumnName("note");
            entity.Property(e => e.PublicKey).HasColumnName("public_key");
            entity.Property(e => e.HashedSecretKey).HasColumnName("hashed_secret_key");
            entity.Property(e => e.FastHashedSecretKey).HasColumnName("fast_hashed_secret_key");
            entity.Property(e => e.DisplaySecretKey).HasColumnName("display_secret_key");
            entity.Property(e => e.LastUsedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_used_at");
            entity.Property(e => e.ExpiresAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires_at");
            entity.Property(e => e.IsInAppAgentKey)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_in_app_agent_key");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrgId).HasColumnName("organization_id");
            entity.Property(e => e.Scope)
                .ValueGeneratedNever()
                .HasDefaultValue(ApiKeyScope.Project)
                .HasColumnName("scope");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.CreatedByApiKeyId).HasColumnName("created_by_api_key_id");

            entity.HasOne(d => d.Project).WithMany(p => p.ApiKeys)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("api_keys_project_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.ApiKey)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("api_keys_organization_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.ApiKeysCreated)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("api_keys_created_by_user_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.ApiKeys)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("api_keys_user_id_fkey");

            entity.HasOne(d => d.CreatedByApiKey).WithMany(p => p.ApiKeysCreated)
                .HasForeignKey(d => d.CreatedByApiKeyId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("api_keys_created_by_api_key_id_fkey");
        });

        modelBuilder.Entity<RoleAssignment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("role_assignments_pkey");

            entity.ToTable("role_assignments");

            entity.HasIndex(e => e.OrgId, "role_assignments_org_id_idx");

            entity.HasIndex(e => e.ProjectId, "role_assignments_project_id_idx");

            entity.HasIndex(e => e.PrincipalId, "role_assignments_principal_id_idx");

            entity.HasIndex(e => e.UserId, "role_assignments_user_id_idx");

            entity.HasIndex(e => e.ApiKeyId, "role_assignments_api_key_id_idx");

            entity.HasIndex(e => e.GroupId, "role_assignments_group_id_idx");

            entity.HasIndex(e => e.Tags, "role_assignments_tags_idx")
                .HasMethod("gin")
                .HasOperators("array_ops");

            entity.HasIndex(e => new { e.OwnerId, e.PrincipalId, e.RoleId }, "role_assignments_owner_id_principal_id_role_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OwnerId).HasColumnName("owner_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.PrincipalId).HasColumnName("principal_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.RoleId).HasColumnName("role_id");
            entity.Property(e => e.SystemRole).HasColumnName("system_role");
            entity.Property(e => e.ExpiresAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires_at");
            entity.Property(e => e.Tags)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("tags");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.RoleAssignments)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("role_assignments_project_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.RoleAssignments)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("role_assignments_org_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.RoleAssignments)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("role_assignments_user_id_fkey");

            entity.HasOne(d => d.ApiKey).WithMany(p => p.RoleAssignments)
                .HasForeignKey(d => d.ApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("role_assignments_api_key_id_fkey");

            entity.HasOne(d => d.Group).WithMany(p => p.RoleAssignments)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("role_assignments_group_id_fkey");
        });

        modelBuilder.Entity<GatewayConfig>(entity =>
        {
            entity.HasKey(e => e.OrganizationId).HasName("gateway_configs_pkey");

            entity.ToTable("gateway_configs");

            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.DefaultIngestionProjectId).HasColumnName("default_ingestion_project_id");
            entity.Property(e => e.IngestionMode)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayIngestionMode.Usage)
                .HasColumnName("ingestion_mode");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithOne(p => p.GatewayConfig)
                .HasForeignKey<GatewayConfig>(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_configs_organization_id_fkey");

            entity.HasOne(d => d.DefaultIngestionProject).WithMany(p => p.GatewayConfigs)
                .HasForeignKey(d => d.DefaultIngestionProjectId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_configs_default_ingestion_project_id_fkey");
        });

        modelBuilder.Entity<GatewayAiConnection>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_ai_connections_pkey");

            entity.ToTable("gateway_ai_connections");

            entity.HasIndex(e => new { e.OrganizationId, e.CreatedAt, e.Id }, "gateway_ai_conn_org_created_at_id_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.Status, e.CreatedAt, e.Id }, "gateway_ai_conn_org_status_created_at_id_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.Name }, "gateway_ai_connections_organization_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.EncryptedCredential).HasColumnName("encrypted_credentials");
            entity.Property(e => e.DisplaySecret).HasColumnName("display_secret_key");
            entity.Property(e => e.CreatedById).HasColumnName("created_by_id");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayConnectionStatus.Enabled)
                .HasColumnName("status");
            entity.Property(e => e.AllowedModels)
                .HasColumnType("jsonb")
                .HasColumnName("allowed_models");
            entity.Property(e => e.CustomModels)
                .ValueGeneratedNever()
                .HasDefaultValue("[]")
                .HasColumnType("jsonb")
                .HasColumnName("custom_models");
            entity.Property(e => e.Config)
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.BaseURL).HasColumnName("base_url");
            entity.Property(e => e.ExtraHeaders).HasColumnName("extra_headers");
            entity.Property(e => e.ExtraHeaderKeys)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("extra_header_keys");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayAiConnections)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_ai_connections_organization_id_fkey");
        });

        modelBuilder.Entity<GatewayApiKeyAssociation>(entity =>
        {
            entity.HasKey(e => e.ApiKeyId).HasName("gateway_api_key_associations_pkey");

            entity.ToTable("gateway_api_key_associations");

            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.Metadata)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.AllowedModels)
                .HasColumnType("jsonb")
                .HasColumnName("allowed_models");

            entity.HasOne(d => d.ApiKey).WithOne(p => p.GatewayAssociation)
                .HasForeignKey<GatewayApiKeyAssociation>(d => d.ApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_api_key_associations_api_key_id_fkey");
        });

        modelBuilder.Entity<GatewaySpendLimit>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_spend_limits_pkey");

            entity.ToTable("gateway_spend_limits");

            entity.HasIndex(e => e.OrganizationId, "gateway_spend_limits_organization_id_idx");

            entity.HasIndex(e => e.UserId, "gateway_spend_limits_user_id_idx");

            entity.HasIndex(e => e.GroupId, "gateway_spend_limits_group_id_idx");

            entity.HasIndex(e => new { e.ApiKeyId, e.Interval }, "gateway_spend_limits_api_key_id_interval_key").IsUnique();

            entity.HasIndex(e => new { e.OrganizationId, e.UserId, e.Interval }, "gateway_spend_limits_organization_id_user_id_interval_key").IsUnique();

            entity.HasIndex(e => new { e.OrganizationId, e.GroupId, e.Scope }, "gateway_spend_limits_organization_id_group_id_scope_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Scope).HasColumnName("scope");
            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.Interval).HasColumnName("interval");
            entity.Property(e => e.LimitUsd)
                .HasPrecision(65, 30)
                .HasColumnName("limit_usd");
            entity.Property(e => e.AlertThresholds)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<int> { 100 })
                .HasColumnName("alert_thresholds");
            entity.Property(e => e.CountingStartedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("counting_started_at");
            entity.Property(e => e.OwnerUserId).HasColumnName("owner_user_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewaySpendLimits)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_spend_limits_organization_id_fkey");

            entity.HasOne(d => d.ApiKey).WithMany(p => p.GatewaySpendLimits)
                .HasForeignKey(d => d.ApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_spend_limits_api_key_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.GatewaySpendLimits)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_spend_limits_user_id_fkey");

            entity.HasOne(d => d.Group).WithMany(p => p.GatewaySpendLimits)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_spend_limits_group_id_fkey");

            entity.HasOne(d => d.OwnerUser).WithMany(p => p.GatewaySpendLimitsOwned)
                .HasForeignKey(d => d.OwnerUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_spend_limits_owner_user_id_fkey");
        });

        modelBuilder.Entity<GatewaySpendLimitAlert>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_spend_limit_alerts_pkey");

            entity.ToTable("gateway_spend_limit_alerts");

            entity.HasIndex(e => new { e.SpendLimitId, e.SubjectId, e.Type, e.ThresholdPercent, e.CountingStartedAt, e.WindowStart }, "gateway_spend_limit_alerts_limit_type_counting_window_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.SpendLimitId).HasColumnName("spend_limit_id");
            entity.Property(e => e.SubjectId)
                .ValueGeneratedNever()
                .HasDefaultValue("")
                .HasColumnName("subject_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.ThresholdPercent)
                .ValueGeneratedNever()
                .HasDefaultValue(100)
                .HasColumnName("threshold_percent");
            entity.Property(e => e.CountingStartedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("counting_started_at");
            entity.Property(e => e.WindowStart)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("window_start");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.SpendLimit).WithMany(p => p.Alerts)
                .HasForeignKey(d => d.SpendLimitId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_spend_limit_alerts_spend_limit_id_fkey");
        });

        modelBuilder.Entity<GatewayGuardrail>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_guardrails_pkey");

            entity.ToTable("gateway_guardrails");

            entity.HasIndex(e => new { e.OrganizationId, e.Name }, "gateway_guardrails_organization_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Type)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayGuardrailType.Regex)
                .HasColumnName("type");
            entity.Property(e => e.Action).HasColumnName("action");
            entity.Property(e => e.Scope)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayGuardrailScope.LastTurn)
                .HasColumnName("scope");
            entity.Property(e => e.Targets)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<GatewayGuardrailTarget>())
                .HasColumnName("targets");
            entity.Property(e => e.Config)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.EncryptedCredential).HasColumnName("encrypted_credentials");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.RedactionLabel).HasColumnName("redaction_label");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayGuardrails)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrails_organization_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.GatewayGuardrailsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_guardrails_created_by_fkey");
        });

        modelBuilder.Entity<GatewayGuardrailAssignment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_guardrail_assignments_pkey");

            entity.ToTable("gateway_guardrail_assignments");

            entity.HasIndex(e => new { e.OrganizationId, e.Scope }, "gateway_guardrail_assignments_organization_id_scope_idx");

            entity.HasIndex(e => e.ApiKeyId, "gateway_guardrail_assignments_api_key_id_idx");

            entity.HasIndex(e => new { e.UserId, e.OrganizationId }, "gateway_guardrail_assignments_user_id_organization_id_idx");

            entity.HasIndex(e => new { e.GroupId, e.OrganizationId }, "gateway_guardrail_assignments_group_id_organization_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.GuardrailId).HasColumnName("guardrail_id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Scope).HasColumnName("scope");
            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Guardrail).WithMany(p => p.Assignments)
                .HasForeignKey(d => d.GuardrailId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrail_assignments_guardrail_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayGuardrailAssignments)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrail_assignments_organization_id_fkey");

            entity.HasOne(d => d.ApiKey).WithMany(p => p.GatewayGuardrailAssignments)
                .HasForeignKey(d => d.ApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrail_assignments_api_key_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.GatewayGuardrailAssignments)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrail_assignments_user_id_fkey");

            entity.HasOne(d => d.Group).WithMany(p => p.GatewayGuardrailAssignments)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_guardrail_assignments_group_id_fkey");
        });

        modelBuilder.Entity<GatewayPolicy>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_policies_pkey");

            entity.ToTable("gateway_policies");

            entity.HasAlternateKey(e => new { e.Id, e.Type }).HasName("gateway_policies_id_type_key");

            entity.HasIndex(e => new { e.OrganizationId, e.Type, e.Name }, "gateway_policies_organization_id_type_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Config)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayPolicies)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policies_organization_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.GatewayPoliciesCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_policies_created_by_fkey");
        });

        modelBuilder.Entity<GatewayPolicyAssignment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_policy_assignments_pkey");

            entity.ToTable("gateway_policy_assignments");

            entity.HasIndex(e => e.OrganizationId, "gateway_policy_assignments_organization_id_idx");

            entity.HasIndex(e => e.ApiKeyId, "gateway_policy_assignments_api_key_id_idx");

            entity.HasIndex(e => e.UserId, "gateway_policy_assignments_user_id_idx");

            entity.HasIndex(e => e.GroupId, "gateway_policy_assignments_group_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.PolicyId).HasColumnName("policy_id");
            entity.Property(e => e.PolicyType).HasColumnName("policy_type");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Scope).HasColumnName("scope");
            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Policy).WithMany(p => p.Assignments)
                .HasPrincipalKey(p => new { p.Id, p.Type })
                .HasForeignKey(d => new { d.PolicyId, d.PolicyType })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policy_assignments_policy_id_policy_type_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayPolicyAssignments)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policy_assignments_organization_id_fkey");

            entity.HasOne(d => d.ApiKey).WithMany(p => p.GatewayPolicyAssignments)
                .HasForeignKey(d => d.ApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policy_assignments_api_key_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.GatewayPolicyAssignments)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policy_assignments_user_id_fkey");

            entity.HasOne(d => d.Group).WithMany(p => p.GatewayPolicyAssignments)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_policy_assignments_group_id_fkey");
        });

        modelBuilder.Entity<GatewayVirtualModel>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_virtual_models_pkey");

            entity.ToTable("gateway_virtual_models");

            entity.HasIndex(e => e.OrganizationId, "gateway_virtual_models_organization_id_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.Slug }, "gateway_virtual_models_organization_id_slug_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Slug).HasColumnName("slug");
            entity.Property(e => e.Steps)
                .ValueGeneratedNever()
                .HasDefaultValue("[]")
                .HasColumnType("jsonb")
                .HasColumnName("steps");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayVirtualModels)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_virtual_models_organization_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.GatewayVirtualModelsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_virtual_models_created_by_fkey");
        });

        modelBuilder.Entity<GatewayMcpServer>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_mcp_servers_pkey");

            entity.ToTable("gateway_mcp_servers");

            entity.HasIndex(e => new { e.OrganizationId, e.CreatedAt, e.Id }, "gateway_mcp_servers_org_created_at_id_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.Name }, "gateway_mcp_servers_organization_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Type)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayMcpServerType.Remote)
                .HasColumnName("type");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Url).HasColumnName("url");
            entity.Property(e => e.AuthType)
                .ValueGeneratedNever()
                .HasDefaultValue(GatewayMcpAuthType.None)
                .HasColumnName("auth_type");
            entity.Property(e => e.AuthHeaderName).HasColumnName("auth_header_name");
            entity.Property(e => e.AuthHeaderPrefix).HasColumnName("auth_header_prefix");
            entity.Property(e => e.OauthConfig)
                .HasColumnType("jsonb")
                .HasColumnName("oauth_config");
            entity.Property(e => e.EncryptedCredential).HasColumnName("encrypted_credential");
            entity.Property(e => e.DisabledCapabilities)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<GatewayMcpCapability>())
                .HasColumnName("disabled_capabilities");
            entity.Property(e => e.Instructions).HasColumnName("instructions");
            entity.Property(e => e.VirtualSources)
                .HasColumnType("jsonb")
                .HasColumnName("virtual_sources");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayMcpServers)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_mcp_servers_organization_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.GatewayMcpServersCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("gateway_mcp_servers_created_by_fkey");
        });

        modelBuilder.Entity<GatewayMcpUserCredential>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("gateway_mcp_user_credentials_pkey");

            entity.ToTable("gateway_mcp_user_credentials");

            entity.HasIndex(e => new { e.OrganizationId, e.UserId }, "gateway_mcp_user_credentials_org_user_idx");

            entity.HasIndex(e => e.ServerId, "gateway_mcp_user_credentials_server_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.ServerId, e.UserId }, "gateway_mcp_user_credentials_org_server_user_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.ServerId).HasColumnName("server_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.EncryptedCredential).HasColumnName("encrypted_credential");
            entity.Property(e => e.DisplaySecretKey).HasColumnName("display_secret_key");
            entity.Property(e => e.ExpiresAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.GatewayMcpUserCredentials)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_mcp_user_credentials_organization_id_fkey");

            entity.HasOne(d => d.Server).WithMany(p => p.UserCredentials)
                .HasForeignKey(d => d.ServerId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_mcp_user_credentials_server_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.GatewayMcpUserCredentials)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("gateway_mcp_user_credentials_user_id_fkey");
        });

        modelBuilder.Entity<HaloAutomation>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("halo_automations_pkey");

            entity.ToTable("halo_automations");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedByUserId, e.DeletedAt }, "halo_automations_project_id_created_by_user_id_deleted_at_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Instruction).HasColumnName("instruction");
            entity.Property(e => e.ScheduleCursor)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("schedule_cursor");
            entity.Property(e => e.PausedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("paused_at");
            entity.Property(e => e.DeletedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("deleted_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.HaloAutomations)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("halo_automations_project_id_fkey");

            entity.HasOne(d => d.Creator).WithMany(p => p.HaloAutomations)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("halo_automations_created_by_user_id_fkey");
        });

        modelBuilder.Entity<HaloAutomationTrigger>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("halo_automation_triggers_pkey");

            entity.ToTable("halo_automation_triggers");

            entity.HasIndex(e => new { e.AutomationId, e.Type, e.Position }, "halo_automation_triggers_automation_id_type_position_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.AutomationId).HasColumnName("automation_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.Cron).HasColumnName("cron");
            entity.Property(e => e.TimeZone).HasColumnName("time_zone");

            entity.HasOne(d => d.Automation).WithMany(p => p.Triggers)
                .HasForeignKey(d => d.AutomationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("halo_automation_triggers_automation_id_fkey");
        });

        modelBuilder.Entity<HaloAutomationRun>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("halo_automation_runs_pkey");

            entity.ToTable("halo_automation_runs");

            entity.HasIndex(e => new { e.AutomationId, e.CreatedAt, e.Id }, "halo_automation_runs_automation_id_created_at_id_idx");

            entity.HasIndex(e => new { e.Status, e.ScheduledAt }, "halo_automation_runs_status_scheduled_at_idx");

            entity.HasIndex(e => new { e.AutomationId, e.OccurrenceKey }, "halo_automation_runs_automation_id_occurrence_key_key").IsUnique();

            entity.HasIndex(e => new { e.AgentRunId, e.AgentRunProjectId }, "halo_automation_runs_agent_run_id_agent_run_project_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.AutomationId).HasColumnName("automation_id");
            entity.Property(e => e.OccurrenceKey).HasColumnName("occurrence_key");
            entity.Property(e => e.ScheduledAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("scheduled_at");
            entity.Property(e => e.ManuallyTriggeredByUserId).HasColumnName("manually_triggered_by_user_id");
            entity.Property(e => e.Instruction).HasColumnName("instruction");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.Reason).HasColumnName("reason");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.AgentRunId).HasColumnName("agent_run_id");
            entity.Property(e => e.AgentRunProjectId).HasColumnName("agent_run_project_id");

            entity.HasOne(d => d.Automation).WithMany(p => p.Runs)
                .HasForeignKey(d => d.AutomationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("halo_automation_runs_automation_id_fkey");

            entity.HasOne(d => d.ManuallyTriggeredByUser).WithMany(p => p.ManuallyTriggeredHaloAutomationRuns)
                .HasForeignKey(d => d.ManuallyTriggeredByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("halo_automation_runs_manually_triggered_by_user_id_fkey");

            entity.HasOne(d => d.AgentRun).WithOne(p => p.HaloAutomationRun)
                .HasForeignKey<HaloAutomationRun>(d => new { d.AgentRunId, d.AgentRunProjectId })
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("halo_automation_runs_agent_run_id_agent_run_project_id_fkey");
        });

        modelBuilder.Entity<InAppAgentConversation>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId }).HasName("in_app_agent_conversations_pkey");

            entity.ToTable("in_app_agent_conversations");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedByUserId, e.DeletedAt, e.UpdatedAt, e.Id }, "in_app_agent_conversations_project_user_list_idx");

            entity.HasIndex(e => new { e.ProjectId, e.UpdatedAt }, "in_app_agent_conversations_project_updated_at_idx");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.RenamedByUserAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("renamed_by_user_at");
            entity.Property(e => e.VisibilityScope)
                .ValueGeneratedNever()
                .HasDefaultValue(InAppAgentConversationVisibilityScope.Personal)
                .HasColumnName("visibility_scope");
            entity.Property(e => e.ProviderSessionId).HasColumnName("provider_session_id");
            entity.Property(e => e.AlwaysAllowedTools)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("always_allowed_tools");
            entity.Property(e => e.DeletedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("deleted_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.InAppAgentConversation)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_conversations_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.InAppAgentConversations)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("in_app_agent_conversations_created_by_user_id_fkey");
        });

        modelBuilder.Entity<InAppAgentEvent>(entity =>
        {
            entity.HasKey(e => new { e.ProjectId, e.ConversationId, e.SequenceNumber }).HasName("in_app_agent_events_pkey");

            entity.ToTable("in_app_agent_events");

            entity.HasIndex(e => new { e.ProjectId, e.RunId }, "in_app_agent_events_project_run_idx");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ConversationId).HasColumnName("conversation_id");
            entity.Property(e => e.RunId).HasColumnName("run_id");
            entity.Property(e => e.SequenceNumber).HasColumnName("sequence_number");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Event)
                .HasColumnType("jsonb")
                .HasColumnName("event");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Project).WithMany(p => p.InAppAgentEvent)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_events_project_id_fkey");

            entity.HasOne(d => d.Conversation).WithMany(p => p.Events)
                .HasForeignKey(d => new { d.ConversationId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_events_conversation_id_project_id_fkey");

            entity.HasOne(d => d.Run).WithMany(p => p.Events)
                .HasForeignKey(d => new { d.RunId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_events_run_id_project_id_fkey");
        });

        modelBuilder.Entity<InAppAgentRun>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId }).HasName("in_app_agent_runs_pkey");

            entity.ToTable("in_app_agent_runs");

            entity.HasIndex(e => new { e.ProjectId, e.ConversationId, e.CreatedAt }, "in_app_agent_runs_project_conversation_created_idx");

            entity.HasIndex(e => new { e.ProjectId, e.McpApiKeyId }, "in_app_agent_runs_project_id_mcp_api_key_id_idx");

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ConversationId).HasColumnName("conversation_id");
            entity.Property(e => e.TriggeredByUserId).HasColumnName("triggered_by_user_id");
            entity.Property(e => e.Model).HasColumnName("model");
            entity.Property(e => e.McpApiKeyId).HasColumnName("mcp_api_key_id");
            entity.Property(e => e.ErrorCode).HasColumnName("error_code");
            entity.Property(e => e.ErrorMessage).HasColumnName("error_message");
            entity.Property(e => e.FinishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("finished_at");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.Request)
                .HasColumnType("jsonb")
                .HasColumnName("request");
            entity.Property(e => e.ClaimedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("claimed_at");
            entity.Property(e => e.HeartbeatAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("heartbeat_at");
            entity.Property(e => e.CancelRequestedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("cancel_requested_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.InAppAgentRun)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_runs_project_id_fkey");

            entity.HasOne(d => d.Conversation).WithMany(p => p.Runs)
                .HasForeignKey(d => new { d.ConversationId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_runs_conversation_id_project_id_fkey");

            entity.HasOne(d => d.TriggeredByUser).WithMany(p => p.InAppAgentRuns)
                .HasForeignKey(d => d.TriggeredByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("in_app_agent_runs_triggered_by_user_id_fkey");
        });

        modelBuilder.Entity<InAppAgentPendingToolApproval>(entity =>
        {
            entity.HasKey(e => new { e.ProjectId, e.ConversationId, e.ToolCallId }).HasName("in_app_agent_pending_tool_approvals_pkey");

            entity.ToTable("in_app_agent_pending_tool_approvals");

            entity.HasIndex(e => e.ExpiresAt, "in_app_agent_pending_tool_approvals_expires_at_idx");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ConversationId).HasColumnName("conversation_id");
            entity.Property(e => e.ToolCallId).HasColumnName("tool_call_id");
            entity.Property(e => e.ApprovalFingerprint).HasColumnName("approval_fingerprint");
            entity.Property(e => e.ExpiresAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.InAppAgentPendingToolApproval)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_pending_tool_approvals_project_id_fkey");

            entity.HasOne(d => d.Conversation).WithMany(p => p.PendingToolApprovals)
                .HasForeignKey(d => new { d.ConversationId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("in_app_agent_pending_tool_approvals_conversation_id_projec_fkey");
        });

        modelBuilder.Entity<BackgroundMigration>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("background_migrations_pkey");

            entity.ToTable("background_migrations");

            entity.HasIndex(e => e.Name, "background_migrations_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Script).HasColumnName("script");
            entity.Property(e => e.Args)
                .HasColumnType("jsonb")
                .HasColumnName("args");
            entity.Property(e => e.State)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("state");
            entity.Property(e => e.FinishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("finished_at");
            entity.Property(e => e.FailedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("failed_at");
            entity.Property(e => e.FailedReason).HasColumnName("failed_reason");
            entity.Property(e => e.WorkerId).HasColumnName("worker_id");
            entity.Property(e => e.LockedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("locked_at");
        });

        modelBuilder.Entity<LlmApiKeys>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("llm_api_keys_pkey");

            entity.ToTable("llm_api_keys");

            entity.HasIndex(e => e.Id, "llm_api_keys_id_key").IsUnique();

            entity.HasIndex(e => new { e.ProjectId, e.Provider }, "llm_api_keys_project_id_provider_key").IsUnique();

            entity.HasIndex(e => new { e.OrganizationId, e.Provider }, "llm_api_keys_organization_id_provider_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.Adapter).HasColumnName("adapter");
            entity.Property(e => e.DisplaySecretKey).HasColumnName("display_secret_key");
            entity.Property(e => e.SecretKey).HasColumnName("secret_key");
            entity.Property(e => e.BaseURL).HasColumnName("base_url");
            entity.Property(e => e.CustomModels)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("custom_models");
            entity.Property(e => e.WithDefaultModels)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("with_default_models");
            entity.Property(e => e.ExtraHeaders).HasColumnName("extra_headers");
            entity.Property(e => e.ExtraHeaderKeys)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("extra_header_keys");
            entity.Property(e => e.Config)
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");

            entity.HasOne(d => d.Project).WithMany(p => p.LlmApiKeys)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("llm_api_keys_project_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.OrganizationLlmApiKeys)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("llm_api_keys_organization_id_fkey");
        });

        modelBuilder.Entity<OrganizationMembership>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("organization_memberships_pkey");

            entity.ToTable("organization_memberships");

            entity.HasIndex(e => e.UserId, "organization_memberships_user_id_idx");

            entity.HasIndex(e => new { e.OrgId, e.UserId }, "organization_memberships_org_id_user_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Role).HasColumnName("role");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.OrganizationMemberships)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("organization_memberships_org_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.OrganizationMemberships)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("organization_memberships_user_id_fkey");
        });

        modelBuilder.Entity<Group>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("groups_pkey");

            entity.ToTable("groups");

            entity.HasIndex(e => new { e.OrgId, e.DisplayName }, "groups_org_id_display_name_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.DisplayName).HasColumnName("display_name");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.Source).HasColumnName("source");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.Groups)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("groups_org_id_fkey");
        });

        modelBuilder.Entity<GroupMembership>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("group_memberships_pkey");

            entity.ToTable("group_memberships");

            entity.HasIndex(e => e.OrgMembershipId, "group_memberships_org_membership_id_idx");

            entity.HasIndex(e => new { e.GroupId, e.OrgMembershipId }, "group_memberships_group_id_org_membership_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.OrgMembershipId).HasColumnName("org_membership_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Group).WithMany(p => p.Members)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("group_memberships_group_id_fkey");

            entity.HasOne(d => d.OrganizationMembership).WithMany(p => p.GroupMemberships)
                .HasForeignKey(d => d.OrgMembershipId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("group_memberships_org_membership_id_fkey");
        });

        modelBuilder.Entity<ProjectMembership>(entity =>
        {
            entity.HasKey(e => new { e.ProjectId, e.UserId }).HasName("project_memberships_pkey");

            entity.ToTable("project_memberships");

            entity.HasIndex(e => e.UserId, "project_memberships_user_id_idx");

            entity.HasIndex(e => e.ProjectId, "project_memberships_project_id_idx");

            entity.HasIndex(e => e.OrgMembershipId, "project_memberships_org_membership_id_idx");

            entity.Property(e => e.OrgMembershipId).HasColumnName("org_membership_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Role).HasColumnName("role");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.OrganizationMembership).WithMany(p => p.ProjectMemberships)
                .HasForeignKey(d => d.OrgMembershipId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("project_memberships_org_membership_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.ProjectMembers)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("project_memberships_project_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.ProjectMemberships)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("project_memberships_user_id_fkey");
        });

        modelBuilder.Entity<MembershipInvitation>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("membership_invitations_pkey");

            entity.ToTable("membership_invitations");

            entity.HasIndex(e => e.Id, "membership_invitations_id_key").IsUnique();

            entity.HasIndex(e => e.ProjectId, "membership_invitations_project_id_idx");

            entity.HasIndex(e => e.OrgId, "membership_invitations_org_id_idx");

            entity.HasIndex(e => e.Email, "membership_invitations_email_idx");

            entity.HasIndex(e => new { e.Email, e.OrgId }, "membership_invitations_email_org_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Email).HasColumnName("email");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.OrgRole).HasColumnName("org_role");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ProjectRole).HasColumnName("project_role");
            entity.Property(e => e.InvitedByUserId).HasColumnName("invited_by_user_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.MembershipInvitation)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("membership_invitations_org_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.Invitations)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("membership_invitations_project_id_fkey");

            entity.HasOne(d => d.InvitedByUser).WithMany(p => p.Invitations)
                .HasForeignKey(d => d.InvitedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("membership_invitations_invited_by_user_id_fkey");
        });

        modelBuilder.Entity<TraceSession>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId }).HasName("trace_sessions_pkey");

            entity.ToTable("trace_sessions");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedAt }, "trace_sessions_project_id_created_at_idx").IsDescending(false, true);

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Bookmarked)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("bookmarked");
            entity.Property(e => e.Public)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("public");
            entity.Property(e => e.Environment)
                .ValueGeneratedNever()
                .HasDefaultValue("default")
                .HasColumnName("environment");

            entity.HasOne(d => d.Project).WithMany(p => p.Sessions)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("trace_sessions_project_id_fkey");
        });

        modelBuilder.Entity<ScoreConfig>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("score_configs_pkey");

            entity.ToTable("score_configs");

            entity.HasIndex(e => e.DataType, "score_configs_data_type_idx");

            entity.HasIndex(e => e.IsArchived, "score_configs_is_archived_idx");

            entity.HasIndex(e => e.ProjectId, "score_configs_project_id_idx");

            entity.HasIndex(e => e.Categories, "score_configs_categories_idx");

            entity.HasIndex(e => e.CreatedAt, "score_configs_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "score_configs_updated_at_idx");

            entity.HasIndex(e => new { e.Id, e.ProjectId }, "score_configs_id_project_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.DataType).HasColumnName("data_type");
            entity.Property(e => e.IsArchived)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_archived");
            entity.Property(e => e.MinValue).HasColumnName("min_value");
            entity.Property(e => e.MaxValue).HasColumnName("max_value");
            entity.Property(e => e.Categories)
                .HasColumnType("jsonb")
                .HasColumnName("categories");
            entity.Property(e => e.Description).HasColumnName("description");

            entity.HasOne(d => d.Project).WithMany(p => p.ScoreConfig)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("score_configs_project_id_fkey");
        });

        modelBuilder.Entity<AnnotationQueue>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("annotation_queues_pkey");

            entity.ToTable("annotation_queues");

            entity.HasIndex(e => new { e.Id, e.ProjectId }, "annotation_queues_id_project_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedAt }, "annotation_queues_project_id_created_at_idx");

            entity.HasIndex(e => new { e.ProjectId, e.SessionViewId }, "annotation_queues_project_id_session_view_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Name }, "annotation_queues_project_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.ScoreConfigIds)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("score_config_ids");
            entity.Property(e => e.SessionViewId).HasColumnName("session_view_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.SessionView).WithMany(p => p.AnnotationQueues)
                .HasPrincipalKey(p => new { p.ProjectId, p.Id })
                .HasForeignKey(d => new { d.ProjectId, d.SessionViewId })
                .OnDelete(DeleteBehavior.ClientNoAction)
                .HasConstraintName("annotation_queues_project_id_session_view_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.AnnotationQueue)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queues_project_id_fkey");
        });

        modelBuilder.Entity<AnnotationQueueItem>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("annotation_queue_items_pkey");

            entity.ToTable("annotation_queue_items");

            entity.HasIndex(e => new { e.ProjectId, e.QueueId, e.Status }, "annotation_queue_items_project_id_queue_id_status_idx");

            entity.HasIndex(e => new { e.ProjectId, e.QueueId, e.CreatedAt, e.Id }, "annotation_queue_items_project_id_queue_id_created_at_id_idx");

            entity.HasIndex(e => new { e.ObjectId, e.ObjectType, e.ProjectId, e.QueueId }, "annotation_queue_items_object_id_object_type_project_id_que_idx");

            entity.HasIndex(e => e.AnnotatorUserId, "annotation_queue_items_annotator_user_id_idx");

            entity.HasIndex(e => e.CreatedAt, "annotation_queue_items_created_at_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.QueueId).HasColumnName("queue_id");
            entity.Property(e => e.ObjectId).HasColumnName("object_id");
            entity.Property(e => e.ObjectType).HasColumnName("object_type");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(AnnotationQueueStatus.Pending)
                .HasColumnName("status");
            entity.Property(e => e.LockedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("locked_at");
            entity.Property(e => e.LockedByUserId).HasColumnName("locked_by_user_id");
            entity.Property(e => e.AnnotatorUserId).HasColumnName("annotator_user_id");
            entity.Property(e => e.CompletedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("completed_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Queue).WithMany(p => p.AnnotationQueueItem)
                .HasForeignKey(d => d.QueueId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queue_items_queue_id_fkey");

            entity.HasOne(d => d.LockedByUser).WithMany(p => p.AnnotatedLockedItem)
                .HasForeignKey(d => d.LockedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("annotation_queue_items_locked_by_user_id_fkey");

            entity.HasOne(d => d.AnnotatorUser).WithMany(p => p.AnnotatedCompletedItem)
                .HasForeignKey(d => d.AnnotatorUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("annotation_queue_items_annotator_user_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.AnnotationQueueItem)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queue_items_project_id_fkey");
        });

        modelBuilder.Entity<AnnotationQueueAssignment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("annotation_queue_assignments_pkey");

            entity.ToTable("annotation_queue_assignments");

            entity.HasIndex(e => new { e.ProjectId, e.QueueId, e.UserId }, "annotation_queue_assignments_project_id_queue_id_user_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.QueueId).HasColumnName("queue_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.AnnotationQueueAssignment)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queue_assignments_project_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.AnnotationQueueAssignment)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queue_assignments_user_id_fkey");

            entity.HasOne(d => d.Queue).WithMany(p => p.AnnotationQueueAssignment)
                .HasForeignKey(d => d.QueueId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("annotation_queue_assignments_queue_id_fkey");
        });

        modelBuilder.Entity<CronJobs>(entity =>
        {
            entity.HasKey(e => e.Name).HasName("cron_jobs_pkey");

            entity.ToTable("cron_jobs");

            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.LastRun)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_run");
            entity.Property(e => e.JobStartedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("job_started_at");
            entity.Property(e => e.State).HasColumnName("state");
        });

        modelBuilder.Entity<Dataset>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId }).HasName("datasets_pkey");

            entity.ToTable("datasets");

            entity.HasIndex(e => e.CreatedAt, "datasets_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "datasets_updated_at_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Name }, "datasets_project_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Metadata)
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.RemoteExperimentUrl).HasColumnName("remote_experiment_url");
            entity.Property(e => e.RemoteExperimentPayload)
                .HasColumnType("jsonb")
                .HasColumnName("remote_experiment_payload");
            entity.Property(e => e.RemoteExperimentEnabled)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("remote_experiment_enabled");
            entity.Property(e => e.RemoteExperimentSecretKey).HasColumnName("remote_experiment_secret_key");
            entity.Property(e => e.RemoteExperimentDisplaySecretKey).HasColumnName("remote_experiment_display_secret_key");
            entity.Property(e => e.RemoteExperimentRequestHeaders)
                .HasColumnType("jsonb")
                .HasColumnName("remote_experiment_request_headers");
            entity.Property(e => e.RemoteExperimentDisplayHeaders)
                .HasColumnType("jsonb")
                .HasColumnName("remote_experiment_display_headers");
            entity.Property(e => e.InputSchema)
                .HasColumnType("json")
                .HasColumnName("input_schema");
            entity.Property(e => e.ExpectedOutputSchema)
                .HasColumnType("json")
                .HasColumnName("expected_output_schema");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.Dataset)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("datasets_project_id_fkey");
        });

        modelBuilder.Entity<DatasetItem>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId, e.ValidFrom }).HasName("dataset_items_pkey");

            entity.ToTable("dataset_items");

            entity.HasIndex(e => new { e.ProjectId, e.ValidTo }, "dataset_items_project_id_valid_to_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Id, e.ValidFrom }, "dataset_items_project_id_id_valid_from_idx");

            entity.HasIndex(e => e.SourceTraceId, "dataset_items_source_trace_id_idx").HasMethod("hash");

            entity.HasIndex(e => e.SourceObservationId, "dataset_items_source_observation_id_idx").HasMethod("hash");

            entity.HasIndex(e => e.DatasetId, "dataset_items_dataset_id_idx").HasMethod("hash");

            entity.HasIndex(e => e.CreatedAt, "dataset_items_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "dataset_items_updated_at_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(DatasetStatus.Active)
                .HasColumnName("status");
            entity.Property(e => e.Input)
                .HasColumnType("jsonb")
                .HasColumnName("input");
            entity.Property(e => e.ExpectedOutput)
                .HasColumnType("jsonb")
                .HasColumnName("expected_output");
            entity.Property(e => e.Metadata)
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.SourceTraceId).HasColumnName("source_trace_id");
            entity.Property(e => e.SourceObservationId).HasColumnName("source_observation_id");
            entity.Property(e => e.DatasetId).HasColumnName("dataset_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ValidFrom)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("valid_from");
            entity.Property(e => e.ValidTo)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("valid_to");
            entity.Property(e => e.IsDeleted)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_deleted");

            entity.HasOne(d => d.Dataset).WithMany(p => p.DatasetItems)
                .HasForeignKey(d => new { d.DatasetId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("dataset_items_dataset_id_project_id_fkey");
        });

        modelBuilder.Entity<DatasetRuns>(entity =>
        {
            entity.HasKey(e => new { e.Id, e.ProjectId }).HasName("dataset_runs_pkey");

            entity.ToTable("dataset_runs");

            entity.HasIndex(e => e.DatasetId, "dataset_runs_dataset_id_idx").HasMethod("hash");

            entity.HasIndex(e => e.CreatedAt, "dataset_runs_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "dataset_runs_updated_at_idx");

            entity.HasIndex(e => new { e.DatasetId, e.ProjectId, e.Name }, "dataset_runs_dataset_id_project_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Metadata)
                .HasColumnType("jsonb")
                .HasColumnName("metadata");
            entity.Property(e => e.DatasetId).HasColumnName("dataset_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Dataset).WithMany(p => p.DatasetRuns)
                .HasForeignKey(d => new { d.DatasetId, d.ProjectId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("dataset_runs_dataset_id_project_id_fkey");
        });

        modelBuilder.Entity<Comment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("comments_pkey");

            entity.ToTable("comments");

            entity.HasIndex(e => new { e.ProjectId, e.ObjectType, e.ObjectId }, "comments_project_id_object_type_object_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ObjectType).HasColumnName("object_type");
            entity.Property(e => e.ObjectId).HasColumnName("object_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.Content).HasColumnName("content");
            entity.Property(e => e.AuthorUserId).HasColumnName("author_user_id");
            entity.Property(e => e.DataField).HasColumnName("data_field");
            entity.Property(e => e.Path)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("path");
            entity.Property(e => e.RangeStart)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<int>())
                .HasColumnName("range_start");
            entity.Property(e => e.RangeEnd)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<int>())
                .HasColumnName("range_end");

            entity.HasOne(d => d.Project).WithMany(p => p.Comment)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("comments_project_id_fkey");
        });

        modelBuilder.Entity<CommentReaction>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("comment_reactions_pkey");

            entity.ToTable("comment_reactions");

            entity.HasIndex(e => new { e.CommentId, e.UserId, e.Emoji }, "comment_reactions_comment_id_user_id_emoji_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CommentId).HasColumnName("comment_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Emoji).HasColumnName("emoji");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Project).WithMany(p => p.CommentReactions)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("comment_reactions_project_id_fkey");

            entity.HasOne(d => d.Comment).WithMany(p => p.Reactions)
                .HasForeignKey(d => d.CommentId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("comment_reactions_comment_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.CommentReactions)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("comment_reactions_user_id_fkey");
        });

        modelBuilder.Entity<NotificationPreference>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("notification_preferences_pkey");

            entity.ToTable("notification_preferences");

            entity.HasIndex(e => new { e.UserId, e.ProjectId, e.Channel, e.Type }, "notification_preferences_user_id_project_id_channel_type_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Channel).HasColumnName("channel");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Enabled)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("enabled");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.User).WithMany(p => p.NotificationPreferences)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("notification_preferences_user_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.NotificationPreference)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("notification_preferences_project_id_fkey");
        });

        modelBuilder.Entity<Prompt>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("prompts_pkey");

            entity.ToTable("prompts");

            entity.HasIndex(e => new { e.ProjectId, e.Id }, "prompts_project_id_id_idx");

            entity.HasIndex(e => e.CreatedAt, "prompts_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "prompts_updated_at_idx");

            entity.HasIndex(e => e.Tags, "prompts_tags_idx")
                .HasMethod("gin")
                .HasOperators("array_ops");

            entity.HasIndex(e => new { e.ProjectId, e.Name, e.Version }, "prompts_project_id_name_version_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.Prompt1)
                .HasColumnType("jsonb")
                .HasColumnName("prompt");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.Type)
                .ValueGeneratedNever()
                .HasDefaultValue("text")
                .HasColumnName("type");
            entity.Property(e => e.IsActive).HasColumnName("is_active");
            entity.Property(e => e.Config)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("json")
                .HasColumnName("config");
            entity.Property(e => e.Tags)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("tags");
            entity.Property(e => e.Labels)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("labels");
            entity.Property(e => e.CommitMessage).HasColumnName("commit_message");

            entity.HasOne(d => d.Project).WithMany(p => p.Prompt)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prompts_project_id_fkey");
        });

        modelBuilder.Entity<PromptDependency>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("prompt_dependencies_pkey");

            entity.ToTable("prompt_dependencies");

            entity.HasIndex(e => new { e.ProjectId, e.ParentId }, "prompt_dependencies_project_id_parent_id");

            entity.HasIndex(e => new { e.ProjectId, e.ChildName }, "prompt_dependencies_project_id_child_name");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.ParentId).HasColumnName("parent_id");
            entity.Property(e => e.ChildName).HasColumnName("child_name");
            entity.Property(e => e.ChildLabel).HasColumnName("child_label");
            entity.Property(e => e.ChildVersion).HasColumnName("child_version");

            entity.HasOne(d => d.Project).WithMany(p => p.PromptDependency)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prompt_dependencies_project_id_fkey");

            entity.HasOne(d => d.Parent).WithMany(p => p.PromptDependency)
                .HasForeignKey(d => d.ParentId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prompt_dependencies_parent_id_fkey");
        });

        modelBuilder.Entity<PromptProtectedLabels>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("prompt_protected_labels_pkey");

            entity.ToTable("prompt_protected_labels");

            entity.HasIndex(e => new { e.ProjectId, e.Label }, "prompt_protected_labels_project_id_label_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Label).HasColumnName("label");

            entity.HasOne(d => d.Project).WithMany(p => p.PromptProtectedLabels)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prompt_protected_labels_project_id_fkey");
        });

        modelBuilder.Entity<Skill>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("skills_pkey");

            entity.ToTable("skills");

            entity.HasIndex(e => e.CreatedAt, "skills_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "skills_updated_at_idx");

            entity.HasIndex(e => e.Tags, "skills_tags_idx")
                .HasMethod("gin")
                .HasOperators("array_ops");

            entity.HasIndex(e => e.Labels, "skills_labels_idx")
                .HasMethod("gin")
                .HasOperators("array_ops");

            entity.HasIndex(e => new { e.ProjectId, e.Name, e.Version }, "skills_project_id_name_version_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Frontmatter)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("frontmatter");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.Tags)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("tags");
            entity.Property(e => e.Labels)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("labels");
            entity.Property(e => e.CommitMessage).HasColumnName("commit_message");

            entity.HasOne(d => d.Project).WithMany(p => p.Skill)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("skills_project_id_fkey");
        });

        modelBuilder.Entity<SkillFile>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("skill_files_pkey");

            entity.ToTable("skill_files");

            entity.HasIndex(e => new { e.ProjectId, e.BlobId }, "skill_files_project_id_blob_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.SkillId, e.Path }, "skill_files_project_id_skill_id_path_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.SkillId).HasColumnName("skill_id");
            entity.Property(e => e.BlobId).HasColumnName("blob_id");
            entity.Property(e => e.Path).HasColumnName("path");

            entity.HasOne(d => d.Project).WithMany(p => p.SkillFile)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("skill_files_project_id_fkey");

            entity.HasOne(d => d.Skill).WithMany(p => p.Files)
                .HasForeignKey(d => d.SkillId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("skill_files_skill_id_fkey");

            entity.HasOne(d => d.Blob).WithMany(p => p.Files)
                .HasForeignKey(d => d.BlobId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("skill_files_blob_id_fkey");
        });

        modelBuilder.Entity<SkillBlob>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("skill_blobs_pkey");

            entity.ToTable("skill_blobs");

            entity.HasIndex(e => new { e.ProjectId, e.Sha256Hash }, "skill_blobs_project_id_sha_256_hash_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Sha256Hash)
                .HasMaxLength(44)
                .IsFixedLength()
                .HasColumnName("sha_256_hash");
            entity.Property(e => e.ContentType).HasColumnName("content_type");
            entity.Property(e => e.ContentLength).HasColumnName("content_length");
            entity.Property(e => e.Content).HasColumnName("content");

            entity.HasOne(d => d.Project).WithMany(p => p.SkillBlob)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("skill_blobs_project_id_fkey");
        });

        modelBuilder.Entity<Model>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("models_pkey");

            entity.ToTable("models");

            entity.HasIndex(e => e.ModelName, "models_model_name_idx");

            entity.HasIndex(e => e.Scope, "models_scope_idx");

            entity.HasIndex(e => new { e.ProjectId, e.ModelName, e.StartDate, e.Unit }, "models_project_id_model_name_start_date_unit_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.Scope).HasColumnName("scope");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.ModelName).HasColumnName("model_name");
            entity.Property(e => e.MatchPattern).HasColumnName("match_pattern");
            entity.Property(e => e.StartDate)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("start_date");
            entity.Property(e => e.InputPrice)
                .HasPrecision(65, 30)
                .HasColumnName("input_price");
            entity.Property(e => e.OutputPrice)
                .HasPrecision(65, 30)
                .HasColumnName("output_price");
            entity.Property(e => e.TotalPrice)
                .HasPrecision(65, 30)
                .HasColumnName("total_price");
            entity.Property(e => e.Unit).HasColumnName("unit");
            entity.Property(e => e.TokenizerId).HasColumnName("tokenizer_id");
            entity.Property(e => e.TokenizerConfig)
                .HasColumnType("jsonb")
                .HasColumnName("tokenizer_config");

            entity.HasOne(d => d.Project).WithMany(p => p.Model)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("models_project_id_fkey");

            entity.HasOne(d => d.Organization).WithMany(p => p.Models)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("models_organization_id_fkey");
        });

        modelBuilder.Entity<Price>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("prices_pkey");

            entity.ToTable("prices");

            entity.HasIndex(e => e.PricingTierId, "prices_pricing_tier_id_idx");

            entity.HasIndex(e => new { e.ModelId, e.UsageType, e.PricingTierId }, "prices_model_id_usage_type_pricing_tier_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ModelId).HasColumnName("model_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.PricingTierId).HasColumnName("pricing_tier_id");
            entity.Property(e => e.UsageType).HasColumnName("usage_type");
            entity.Property(e => e.Price1)
                .HasPrecision(65, 30)
                .HasColumnName("price");

            entity.HasOne(d => d.Model).WithMany(p => p.Price)
                .HasForeignKey(d => d.ModelId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prices_model_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.Price)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prices_project_id_fkey");

            entity.HasOne(d => d.PricingTier).WithMany(p => p.Prices)
                .HasForeignKey(d => d.PricingTierId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("prices_pricing_tier_id_fkey");
        });

        modelBuilder.Entity<PricingTier>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("pricing_tiers_pkey");

            entity.ToTable("pricing_tiers");

            entity.HasIndex(e => new { e.ModelId, e.Priority }, "pricing_tiers_model_id_priority_key").IsUnique();

            entity.HasIndex(e => new { e.ModelId, e.Name }, "pricing_tiers_model_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ModelId).HasColumnName("model_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.IsDefault)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_default");
            entity.Property(e => e.Priority).HasColumnName("priority");
            entity.Property(e => e.Conditions)
                .HasColumnType("jsonb")
                .HasColumnName("conditions");

            entity.HasOne(d => d.Model).WithMany(p => p.PricingTiers)
                .HasForeignKey(d => d.ModelId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("pricing_tiers_model_id_fkey");
        });

        modelBuilder.Entity<AuditLog>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("audit_logs_pkey");

            entity.ToTable("audit_logs");

            entity.HasIndex(e => e.ProjectId, "audit_logs_project_id_idx");

            entity.HasIndex(e => e.ApiKeyId, "audit_logs_api_key_id_idx");

            entity.HasIndex(e => e.UserId, "audit_logs_user_id_idx");

            entity.HasIndex(e => e.OrgId, "audit_logs_org_id_idx");

            entity.HasIndex(e => e.CreatedAt, "audit_logs_created_at_idx");

            entity.HasIndex(e => e.UpdatedAt, "audit_logs_updated_at_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.Type)
                .ValueGeneratedNever()
                .HasDefaultValue(AuditLogRecordType.User)
                .HasColumnName("type");
            entity.Property(e => e.ApiKeyId).HasColumnName("api_key_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.UserOrgRole).HasColumnName("user_org_role");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserProjectRole).HasColumnName("user_project_role");
            entity.Property(e => e.ResourceType).HasColumnName("resource_type");
            entity.Property(e => e.ResourceId).HasColumnName("resource_id");
            entity.Property(e => e.Action).HasColumnName("action");
            entity.Property(e => e.Before).HasColumnName("before");
            entity.Property(e => e.After).HasColumnName("after");
        });

        modelBuilder.Entity<AuditLogStaging>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("audit_log_staging_pkey");

            entity.ToTable("audit_log_staging");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.Payload)
                .HasColumnType("jsonb")
                .HasColumnName("payload");
            entity.Property(e => e.FailedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("failed_at");
            entity.Property(e => e.LastError).HasColumnName("last_error");
        });

        modelBuilder.Entity<EvalTemplate>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("eval_templates_pkey");

            entity.ToTable("eval_templates");

            entity.HasIndex(e => new { e.ProjectId, e.Id }, "eval_templates_project_id_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Name, e.Version }, "eval_templates_project_id_name_version_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.Prompt).HasColumnName("prompt");
            entity.Property(e => e.Type)
                .ValueGeneratedNever()
                .HasDefaultValue(EvalTemplateType.LlmAsJudge)
                .HasColumnName("type");
            entity.Property(e => e.Partner).HasColumnName("partner");
            entity.Property(e => e.Model).HasColumnName("model");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.ModelParams)
                .HasColumnType("jsonb")
                .HasColumnName("model_params");
            entity.Property(e => e.Vars)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("vars");
            entity.Property(e => e.OutputDefinition)
                .HasColumnType("jsonb")
                .HasColumnName("output_schema");
            entity.Property(e => e.SourceCode)
                .HasMaxLength(262144)
                .HasColumnName("source_code");
            entity.Property(e => e.SourceCodeLanguage).HasColumnName("source_code_language");

            entity.HasOne(d => d.Project).WithMany(p => p.EvalTemplate)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("eval_templates_project_id_fkey");
        });

        modelBuilder.Entity<Evaluator>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("evaluators_pkey");

            entity.ToTable("evaluators");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedAt }, "evaluators_project_id_created_at_idx").IsDescending(false, true);

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.IsBuiltIn)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_built_in");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.BlockedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("blocked_at");
            entity.Property(e => e.BlockReason).HasColumnName("block_reason");
            entity.Property(e => e.BlockMessage).HasColumnName("block_message");

            entity.HasOne(d => d.Project).WithMany(p => p.Evaluator)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluators_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.EvaluatorsCreated)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("evaluators_created_by_user_id_fkey");
        });

        modelBuilder.Entity<FacetEvaluatorOutputConfig>(entity =>
        {
            entity.HasKey(e => e.EvaluatorId).HasName("facet_evaluator_output_configs_pkey");

            entity.ToTable("facet_evaluator_output_configs");

            entity.HasIndex(e => e.ProjectId, "facet_evaluator_output_configs_project_id_idx");

            entity.Property(e => e.EvaluatorId).HasColumnName("evaluator_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Clustering)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("clustering");
            entity.Property(e => e.Display)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("display");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Evaluator).WithOne(p => p.FacetOutputConfig)
                .HasForeignKey<FacetEvaluatorOutputConfig>(d => d.EvaluatorId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("facet_evaluator_output_configs_evaluator_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.FacetEvaluatorOutputConfigs)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("facet_evaluator_output_configs_project_id_fkey");
        });

        modelBuilder.Entity<EvaluatorVersion>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("evaluator_versions_pkey");

            entity.ToTable("evaluator_versions");

            entity.HasAlternateKey(e => new { e.EvaluatorId, e.Version }).HasName("evaluator_versions_evaluator_id_version_key");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.EvaluatorId).HasColumnName("evaluator_id");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.Prompt).HasColumnName("prompt");
            entity.Property(e => e.PromptMessages)
                .HasColumnType("jsonb")
                .HasColumnName("prompt_messages");
            entity.Property(e => e.Partner).HasColumnName("partner");
            entity.Property(e => e.Model).HasColumnName("model");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.ModelParams)
                .HasColumnType("jsonb")
                .HasColumnName("model_params");
            entity.Property(e => e.Vars)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("vars");
            entity.Property(e => e.VariableMapping)
                .HasColumnType("jsonb")
                .HasColumnName("variable_mapping");
            entity.Property(e => e.OutputDefinition)
                .HasColumnType("jsonb")
                .HasColumnName("output_definition");
            entity.Property(e => e.SourceCode)
                .HasMaxLength(262144)
                .HasColumnName("source_code");
            entity.Property(e => e.SourceCodeLanguage).HasColumnName("source_code_language");
            entity.Property(e => e.Questions)
                .HasColumnType("jsonb")
                .HasColumnName("questions");

            entity.HasOne(d => d.Evaluator).WithMany(p => p.Versions)
                .HasForeignKey(d => d.EvaluatorId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluator_versions_evaluator_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.EvaluatorVersionsCreated)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("evaluator_versions_created_by_user_id_fkey");
        });

        modelBuilder.Entity<JobConfiguration>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("job_configurations_pkey");

            entity.ToTable("job_configurations");

            entity.HasIndex(e => new { e.ProjectId, e.Id }, "job_configurations_project_id_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.JobType).HasColumnName("job_type");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(JobConfigState.Active)
                .HasColumnName("status");
            entity.Property(e => e.BlockedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("blocked_at");
            entity.Property(e => e.BlockReason).HasColumnName("block_reason");
            entity.Property(e => e.BlockMessage).HasColumnName("block_message");
            entity.Property(e => e.EvalTemplateId).HasColumnName("eval_template_id");
            entity.Property(e => e.ScoreName).HasColumnName("score_name");
            entity.Property(e => e.Filter)
                .HasColumnType("jsonb")
                .HasColumnName("filter");
            entity.Property(e => e.TargetObject).HasColumnName("target_object");
            entity.Property(e => e.VariableMapping)
                .HasColumnType("jsonb")
                .HasColumnName("variable_mapping");
            entity.Property(e => e.Sampling)
                .HasPrecision(65, 30)
                .HasColumnName("sampling");
            entity.Property(e => e.Delay).HasColumnName("delay");
            entity.Property(e => e.TimeScope)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string> { "NEW" })
                .HasColumnName("time_scope");

            entity.HasOne(d => d.Project).WithMany(p => p.JobConfiguration)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("job_configurations_project_id_fkey");

            entity.HasOne(d => d.EvalTemplate).WithMany(p => p.JobConfiguration)
                .HasForeignKey(d => d.EvalTemplateId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("job_configurations_eval_template_id_fkey");
        });

        modelBuilder.Entity<EvaluationRule>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("evaluation_rules_pkey");

            entity.ToTable("evaluation_rules");

            entity.HasIndex(e => new { e.ProjectId, e.UpdatedAt }, "evaluation_rules_project_id_updated_at_idx").IsDescending(false, true);

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(JobConfigState.Active)
                .HasColumnName("status");
            entity.Property(e => e.TargetObject).HasColumnName("target_object");
            entity.Property(e => e.Filter)
                .HasColumnType("jsonb")
                .HasColumnName("filter");
            entity.Property(e => e.Sampling)
                .HasPrecision(65, 30)
                .HasColumnName("sampling");
            entity.Property(e => e.Delay).HasColumnName("delay");
            entity.Property(e => e.IdleTime).HasColumnName("idle_time");
            entity.Property(e => e.TimeScope)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string> { "NEW" })
                .HasColumnName("time_scope");

            entity.HasOne(d => d.Project).WithMany(p => p.EvaluationRule)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluation_rules_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.EvaluationRulesCreated)
                .HasForeignKey(d => d.CreatedByUserId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("evaluation_rules_created_by_user_id_fkey");
        });

        modelBuilder.Entity<TracingReadinessSettings>(entity =>
        {
            entity.HasKey(e => e.ProjectId).HasName("tracing_readiness_settings_pkey");

            entity.ToTable("tracing_readiness_settings");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.TraceIdleMs).HasColumnName("trace_idle_ms");
            entity.Property(e => e.SessionIdleMs).HasColumnName("session_idle_ms");

            entity.HasOne(d => d.Project).WithOne(p => p.TracingReadinessSettings)
                .HasForeignKey<TracingReadinessSettings>(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("tracing_readiness_settings_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.TracingReadinessCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("tracing_readiness_settings_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.TracingReadinessUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("tracing_readiness_settings_updated_by_fkey");
        });

        modelBuilder.Entity<EvaluationRuleEvaluatorAssignment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("evaluation_rule_evaluator_assignments_pkey");

            entity.ToTable("evaluation_rule_evaluator_assignments");

            entity.HasIndex(e => e.ProjectId, "evaluation_rule_assignments_project_id_idx");

            entity.HasIndex(e => e.EvaluatorId, "evaluation_rule_assignments_evaluator_id_idx");

            entity.HasIndex(e => new { e.EvaluationRuleId, e.EvaluatorId }, "evaluation_rule_assignments_rule_evaluator_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.EvaluationRuleId).HasColumnName("evaluation_rule_id");
            entity.Property(e => e.EvaluatorId).HasColumnName("evaluator_id");
            entity.Property(e => e.VariableMapping)
                .HasColumnType("jsonb")
                .HasColumnName("variable_mapping");

            entity.HasOne(d => d.Project).WithMany(p => p.EvaluationRuleEvaluatorAssignment)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluation_rule_evaluator_assignments_project_id_fkey");

            entity.HasOne(d => d.EvaluationRule).WithMany(p => p.Assignments)
                .HasForeignKey(d => d.EvaluationRuleId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluation_rule_evaluator_assignments_evaluation_rule_id_fkey");

            entity.HasOne(d => d.Evaluator).WithMany(p => p.Assignments)
                .HasForeignKey(d => d.EvaluatorId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("evaluation_rule_evaluator_assignments_evaluator_id_fkey");
        });

        modelBuilder.Entity<JobExecution>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("job_executions_pkey");

            entity.ToTable("job_executions");

            entity.HasIndex(e => new { e.ProjectId, e.JobConfigurationId, e.JobInputTraceId }, "job_executions_project_id_job_configuration_id_job_input_tr_idx");

            entity.HasIndex(e => new { e.ProjectId, e.JobOutputScoreId }, "job_executions_project_id_job_output_score_id_idx");

            entity.HasIndex(e => e.JobConfigurationId, "job_executions_job_configuration_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.JobConfigurationId).HasColumnName("job_configuration_id");
            entity.Property(e => e.JobTemplateId).HasColumnName("job_template_id");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.StartTime)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("start_time");
            entity.Property(e => e.EndTime)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("end_time");
            entity.Property(e => e.Error).HasColumnName("error");
            entity.Property(e => e.JobInputTraceId).HasColumnName("job_input_trace_id");
            entity.Property(e => e.JobInputTraceTimestamp)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("job_input_trace_timestamp");
            entity.Property(e => e.JobInputObservationId).HasColumnName("job_input_observation_id");
            entity.Property(e => e.JobInputDatasetItemId).HasColumnName("job_input_dataset_item_id");
            entity.Property(e => e.JobInputDatasetItemValidFrom)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("job_input_dataset_item_valid_from");
            entity.Property(e => e.JobOutputScoreId).HasColumnName("job_output_score_id");
            entity.Property(e => e.ExecutionTraceId).HasColumnName("execution_trace_id");

            entity.HasOne(d => d.Project).WithMany(p => p.JobExecution)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("job_executions_project_id_fkey");
        });

        modelBuilder.Entity<DefaultLlmModel>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("default_llm_models_pkey");

            entity.ToTable("default_llm_models");

            entity.HasIndex(e => e.ProjectId, "default_llm_models_project_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.LlmApiKeyId).HasColumnName("llm_api_key_id");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.Adapter).HasColumnName("adapter");
            entity.Property(e => e.Model).HasColumnName("model");
            entity.Property(e => e.ModelParams)
                .HasColumnType("jsonb")
                .HasColumnName("model_params");

            entity.HasOne(d => d.Project).WithMany(p => p.DefaultLlmModel)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("default_llm_models_project_id_fkey");

            entity.HasOne(d => d.LlmApiKey).WithMany(p => p.DefaultLlmModel)
                .HasForeignKey(d => d.LlmApiKeyId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("default_llm_models_llm_api_key_id_fkey");
        });

        modelBuilder.Entity<TopicConfig>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("topic_configs_pkey");

            entity.ToTable("topic_configs");

            entity.HasIndex(e => e.ProjectId, "topic_configs_project_id_key").IsUnique();

            entity.HasIndex(e => e.OrganizationId, "topic_configs_organization_id_key").IsUnique();

            entity.HasIndex(e => e.SummaryLlmApiKeyId, "topic_configs_summary_llm_api_key_id_idx");

            entity.HasIndex(e => e.EmbeddingLlmApiKeyId, "topic_configs_embedding_llm_api_key_id_idx");

            entity.HasIndex(e => e.ClusteringLlmApiKeyId, "topic_configs_clustering_llm_api_key_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.MaxSamplingRate).HasColumnName("max_sampling_rate");
            entity.Property(e => e.Enabled)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("enabled");
            entity.Property(e => e.BlockedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("blocked_at");
            entity.Property(e => e.BlockReason).HasColumnName("block_reason");
            entity.Property(e => e.BlockMessage).HasColumnName("block_message");
            entity.Property(e => e.SummaryLlmApiKeyId).HasColumnName("summary_llm_api_key_id");
            entity.Property(e => e.SummaryModel).HasColumnName("summary_model");
            entity.Property(e => e.SummaryModelParams)
                .HasColumnType("jsonb")
                .HasColumnName("summary_model_params");
            entity.Property(e => e.EmbeddingLlmApiKeyId).HasColumnName("embedding_llm_api_key_id");
            entity.Property(e => e.EmbeddingModel).HasColumnName("embedding_model");
            entity.Property(e => e.EmbeddingDimensions)
                .ValueGeneratedNever()
                .HasDefaultValue(1024)
                .HasColumnName("embedding_dimensions");
            entity.Property(e => e.ClusteringLlmApiKeyId).HasColumnName("clustering_llm_api_key_id");
            entity.Property(e => e.ClusteringModel).HasColumnName("clustering_model");
            entity.Property(e => e.ClusteringModelParams)
                .HasColumnType("jsonb")
                .HasColumnName("clustering_model_params");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.TopicConfigsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("topic_configs_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.TopicConfigsUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("topic_configs_updated_by_fkey");

            entity.HasOne(d => d.Project).WithOne(p => p.TopicConfig)
                .HasForeignKey<TopicConfig>(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("topic_configs_project_id_fkey");

            entity.HasOne(d => d.Organization).WithOne(p => p.TopicConfig)
                .HasForeignKey<TopicConfig>(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("topic_configs_organization_id_fkey");

            entity.HasOne(d => d.SummaryLlmApiKey).WithMany(p => p.TopicSummaryConfigs)
                .HasForeignKey(d => d.SummaryLlmApiKeyId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("topic_configs_summary_llm_api_key_id_fkey");

            entity.HasOne(d => d.EmbeddingLlmApiKey).WithMany(p => p.TopicEmbeddingConfigs)
                .HasForeignKey(d => d.EmbeddingLlmApiKeyId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("topic_configs_embedding_llm_api_key_id_fkey");

            entity.HasOne(d => d.ClusteringLlmApiKey).WithMany(p => p.TopicClusteringConfigs)
                .HasForeignKey(d => d.ClusteringLlmApiKeyId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("topic_configs_clustering_llm_api_key_id_fkey");
        });

        modelBuilder.Entity<SsoConfig>(entity =>
        {
            entity.HasKey(e => e.Domain).HasName("sso_configs_pkey");

            entity.ToTable("sso_configs");

            entity.Property(e => e.Domain)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("domain");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.AuthProvider).HasColumnName("auth_provider");
            entity.Property(e => e.AuthConfig)
                .HasColumnType("jsonb")
                .HasColumnName("auth_config");
        });

        modelBuilder.Entity<VerifiedDomain>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("verified_domains_pkey");

            entity.ToTable("verified_domains");

            entity.HasIndex(e => e.VerificationToken, "verified_domains_verification_token_key").IsUnique();

            entity.HasIndex(e => e.OrganizationId, "verified_domains_organization_id_idx");

            entity.HasIndex(e => new { e.OrganizationId, e.Domain }, "verified_domains_organization_id_domain_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<UuidV4StringGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrganizationId).HasColumnName("organization_id");
            entity.Property(e => e.Domain).HasColumnName("domain");
            entity.Property(e => e.VerificationToken)
                .HasValueGenerator<UuidV4StringGenerator>()
                .HasColumnName("verification_token");
            entity.Property(e => e.VerifiedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("verified_at");
            entity.Property(e => e.CreatedByUserId).HasColumnName("created_by_user_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Organization).WithMany(p => p.VerifiedDomains)
                .HasForeignKey(d => d.OrganizationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("verified_domains_organization_id_fkey");
        });

        modelBuilder.Entity<PosthogIntegration>(entity =>
        {
            entity.HasKey(e => e.ProjectId).HasName("posthog_integrations_pkey");

            entity.ToTable("posthog_integrations");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.EncryptedPosthogApiKey).HasColumnName("encrypted_posthog_api_key");
            entity.Property(e => e.PosthogHostName).HasColumnName("posthog_host_name");
            entity.Property(e => e.LastSyncAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_sync_at");
            entity.Property(e => e.Enabled).HasColumnName("enabled");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.ExportSource)
                .ValueGeneratedNever()
                .HasDefaultValue(AnalyticsIntegrationExportSource.TracesObservations)
                .HasColumnName("export_source");
            entity.Property(e => e.Backfill)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("backfill");
            entity.Property(e => e.LastError).HasColumnName("last_error");
            entity.Property(e => e.LastErrorAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_error_at");

            entity.HasOne(d => d.Project).WithMany(p => p.PosthogIntegration)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("posthog_integrations_project_id_fkey");
        });

        modelBuilder.Entity<MixpanelIntegration>(entity =>
        {
            entity.HasKey(e => e.ProjectId).HasName("mixpanel_integrations_pkey");

            entity.ToTable("mixpanel_integrations");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.EncryptedMixpanelProjectToken).HasColumnName("encrypted_mixpanel_project_token");
            entity.Property(e => e.MixpanelRegion).HasColumnName("mixpanel_region");
            entity.Property(e => e.LastSyncAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_sync_at");
            entity.Property(e => e.Enabled).HasColumnName("enabled");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.ExportSource)
                .ValueGeneratedNever()
                .HasDefaultValue(AnalyticsIntegrationExportSource.TracesObservations)
                .HasColumnName("export_source");
            entity.Property(e => e.Backfill)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("backfill");
            entity.Property(e => e.LastError).HasColumnName("last_error");
            entity.Property(e => e.LastErrorAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_error_at");

            entity.HasOne(d => d.Project).WithMany(p => p.MixpanelIntegration)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("mixpanel_integrations_project_id_fkey");
        });

        modelBuilder.Entity<BlobStorageIntegration>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("blob_storage_integrations_pkey");

            entity.ToTable("blob_storage_integrations");

            entity.HasIndex(e => e.ProjectId, "blob_storage_integrations_project_id_key").IsUnique();

            entity.HasIndex(e => e.OrgId, "blob_storage_integrations_org_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasDefaultValueSql("(gen_random_uuid())::text")
                .HasColumnName("id");
            entity.Property(e => e.Scope)
                .ValueGeneratedNever()
                .HasDefaultValue(BlobStorageIntegrationScope.Project)
                .HasColumnName("scope");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.BucketName).HasColumnName("bucket_name");
            entity.Property(e => e.Prefix).HasColumnName("prefix");
            entity.Property(e => e.AuthType)
                .ValueGeneratedNever()
                .HasDefaultValue(StorageIntegrationAuthType.AccessKeys)
                .HasColumnName("auth_type");
            entity.Property(e => e.AccessKeyId).HasColumnName("access_key_id");
            entity.Property(e => e.SecretAccessKey).HasColumnName("secret_access_key");
            entity.Property(e => e.RoleArn).HasColumnName("role_arn");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.Region).HasColumnName("region");
            entity.Property(e => e.Endpoint).HasColumnName("endpoint");
            entity.Property(e => e.ForcePathStyle).HasColumnName("force_path_style");
            entity.Property(e => e.NextSyncAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("next_sync_at");
            entity.Property(e => e.LastSyncAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_sync_at");
            entity.Property(e => e.Enabled).HasColumnName("enabled");
            entity.Property(e => e.ExportFrequency).HasColumnName("export_frequency");
            entity.Property(e => e.FileType)
                .ValueGeneratedNever()
                .HasDefaultValue(BlobStorageIntegrationFileType.Csv)
                .HasColumnName("file_type");
            entity.Property(e => e.ExportMode)
                .ValueGeneratedNever()
                .HasDefaultValue(BlobStorageExportMode.FullHistory)
                .HasColumnName("export_mode");
            entity.Property(e => e.ExportStartDate)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("export_start_date");
            entity.Property(e => e.ExportSource).HasColumnName("export_source");
            entity.Property(e => e.ExportFieldGroups)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string> { "core", "basic", "time", "io", "metadata", "model", "usage", "prompt", "metrics", "tools", "trace_context" })
                .HasColumnName("export_field_groups");
            entity.Property(e => e.Compressed)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("compressed");
            entity.Property(e => e.ExportTuning)
                .HasColumnType("jsonb")
                .HasColumnName("export_tuning");
            entity.Property(e => e.RunStartedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("run_started_at");
            entity.Property(e => e.Backfill)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("backfill");
            entity.Property(e => e.LastError).HasColumnName("last_error");
            entity.Property(e => e.LastErrorAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_error_at");
            entity.Property(e => e.LastFailureNotificationSentAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_failure_notification_sent_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.BlobStorageIntegration)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("blob_storage_integrations_project_id_fkey");

            entity.HasOne(d => d.Org).WithOne(p => p.BlobStorageIntegration)
                .HasForeignKey<BlobStorageIntegration>(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("blob_storage_integrations_org_id_fkey");
        });

        modelBuilder.Entity<ExternalMediaStorageIntegration>(entity =>
        {
            entity.HasKey(e => e.ProjectId).HasName("external_media_storage_integrations_pkey");

            entity.ToTable("external_media_storage_integrations");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.BucketName).HasColumnName("bucket_name");
            entity.Property(e => e.Prefix).HasColumnName("prefix");
            entity.Property(e => e.AuthType)
                .ValueGeneratedNever()
                .HasDefaultValue(StorageIntegrationAuthType.AccessKeys)
                .HasColumnName("auth_type");
            entity.Property(e => e.AccessKeyId).HasColumnName("access_key_id");
            entity.Property(e => e.SecretAccessKey).HasColumnName("secret_access_key");
            entity.Property(e => e.RoleArn).HasColumnName("role_arn");
            entity.Property(e => e.ExternalId).HasColumnName("external_id");
            entity.Property(e => e.Region).HasColumnName("region");
            entity.Property(e => e.Endpoint).HasColumnName("endpoint");
            entity.Property(e => e.ForcePathStyle).HasColumnName("force_path_style");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithOne(p => p.ExternalMediaStorageIntegration)
                .HasForeignKey<ExternalMediaStorageIntegration>(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("external_media_storage_integrations_project_id_fkey");
        });

        modelBuilder.Entity<WebCalloutEndpoint>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("web_callout_endpoints_pkey");

            entity.ToTable("web_callout_endpoints");

            entity.HasIndex(e => e.ProjectId, "web_callout_endpoints_project_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Enabled }, "web_callout_endpoints_project_id_enabled_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name)
                .ValueGeneratedNever()
                .HasDefaultValue("Default")
                .HasColumnName("name");
            entity.Property(e => e.Url).HasColumnName("url");
            entity.Property(e => e.Enabled)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("enabled");
            entity.Property(e => e.ToastMessage)
                .ValueGeneratedNever()
                .HasDefaultValue("Callout sent")
                .HasColumnName("toast_message");
            entity.Property(e => e.RequestHeaders).HasColumnName("request_headers");
            entity.Property(e => e.RequestHeaderKeys)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("request_header_keys");

            entity.HasOne(d => d.Project).WithMany(p => p.WebCalloutEndpoints)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("web_callout_endpoints_project_id_fkey");
        });

        modelBuilder.Entity<BatchExport>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("batch_exports_pkey");

            entity.ToTable("batch_exports");

            entity.HasIndex(e => new { e.ProjectId, e.UserId }, "batch_exports_project_id_user_id_idx");

            entity.HasIndex(e => e.Status, "batch_exports_status_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.FinishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("finished_at");
            entity.Property(e => e.ExpiresAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("expires_at");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.Query)
                .HasColumnType("jsonb")
                .HasColumnName("query");
            entity.Property(e => e.Format).HasColumnName("format");
            entity.Property(e => e.Url).HasColumnName("url");
            entity.Property(e => e.Log).HasColumnName("log");

            entity.HasOne(d => d.Project).WithMany(p => p.BatchExport)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("batch_exports_project_id_fkey");
        });

        modelBuilder.Entity<BatchAction>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("batch_actions_pkey");

            entity.ToTable("batch_actions");

            entity.HasIndex(e => new { e.ProjectId, e.UserId }, "batch_actions_project_id_user_id_idx");

            entity.HasIndex(e => e.Status, "batch_actions_status_idx");

            entity.HasIndex(e => new { e.ProjectId, e.ActionType }, "batch_actions_project_id_action_type_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ActionType).HasColumnName("action_type");
            entity.Property(e => e.TableName).HasColumnName("table_name");
            entity.Property(e => e.Status).HasColumnName("status");
            entity.Property(e => e.FinishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("finished_at");
            entity.Property(e => e.Query)
                .HasColumnType("jsonb")
                .HasColumnName("query");
            entity.Property(e => e.Config)
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.TotalCount).HasColumnName("total_count");
            entity.Property(e => e.ProcessedCount).HasColumnName("processed_count");
            entity.Property(e => e.FailedCount).HasColumnName("failed_count");
            entity.Property(e => e.Log).HasColumnName("log");
            entity.Property(e => e.Cursor)
                .HasColumnType("jsonb")
                .HasColumnName("cursor");

            entity.HasOne(d => d.Project).WithMany(p => p.BatchAction)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("batch_actions_project_id_fkey");
        });

        modelBuilder.Entity<Media>(entity =>
        {
            entity.HasKey(e => new { e.ProjectId, e.Id }).HasName("media_project_id_id_key");

            entity.ToTable("media");

            entity.HasIndex(e => new { e.ProjectId, e.CreatedAt }, "media_project_id_created_at_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Sha256Hash }, "media_project_id_sha_256_hash_key").IsUnique();

            entity.Property(e => e.Id).HasColumnName("id");
            entity.Property(e => e.Sha256Hash)
                .HasMaxLength(44)
                .IsFixedLength()
                .HasColumnName("sha_256_hash");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.UploadedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("uploaded_at");
            entity.Property(e => e.UploadHttpStatus).HasColumnName("upload_http_status");
            entity.Property(e => e.UploadHttpError).HasColumnName("upload_http_error");
            entity.Property(e => e.BucketPath).HasColumnName("bucket_path");
            entity.Property(e => e.BucketName).HasColumnName("bucket_name");
            entity.Property(e => e.ContentType).HasColumnName("content_type");
            entity.Property(e => e.ContentLength).HasColumnName("content_length");

            entity.HasOne(d => d.Project).WithMany(p => p.Media)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("media_project_id_fkey");
        });

        modelBuilder.Entity<TraceMedia>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("trace_media_pkey");

            entity.ToTable("trace_media");

            entity.HasIndex(e => new { e.ProjectId, e.MediaId }, "trace_media_project_id_media_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.TraceId, e.MediaId, e.Field }, "trace_media_project_id_trace_id_media_id_field_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.MediaId).HasColumnName("media_id");
            entity.Property(e => e.TraceId).HasColumnName("trace_id");
            entity.Property(e => e.Field).HasColumnName("field");
            entity.Property(e => e.Origin)
                .ValueGeneratedNever()
                .HasDefaultValue(MediaAssociationOrigin.Unknown)
                .HasColumnName("origin");
        });

        modelBuilder.Entity<ObservationMedia>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("observation_media_pkey");

            entity.ToTable("observation_media");

            entity.HasIndex(e => new { e.ProjectId, e.MediaId }, "observation_media_project_id_media_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.TraceId, e.ObservationId, e.MediaId, e.Field }, "observation_media_project_id_trace_id_observation_id_media__key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.MediaId).HasColumnName("media_id");
            entity.Property(e => e.TraceId).HasColumnName("trace_id");
            entity.Property(e => e.ObservationId).HasColumnName("observation_id");
            entity.Property(e => e.Field).HasColumnName("field");
            entity.Property(e => e.Origin)
                .ValueGeneratedNever()
                .HasDefaultValue(MediaAssociationOrigin.Unknown)
                .HasColumnName("origin");
        });

        modelBuilder.Entity<DatasetItemMedia>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("dataset_item_media_pkey");

            entity.ToTable("dataset_item_media");

            entity.HasIndex(e => new { e.ProjectId, e.MediaId }, "dataset_item_media_project_id_media_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.DatasetId }, "dataset_item_media_project_id_dataset_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.DatasetItemId, e.DatasetItemValidFrom, e.Field, e.JsonPath }, "dataset_item_media_item_version_field_path_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.MediaId).HasColumnName("media_id");
            entity.Property(e => e.DatasetId).HasColumnName("dataset_id");
            entity.Property(e => e.DatasetItemId).HasColumnName("dataset_item_id");
            entity.Property(e => e.DatasetItemValidFrom)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("dataset_item_valid_from");
            entity.Property(e => e.Field).HasColumnName("field");
            entity.Property(e => e.JsonPath).HasColumnName("json_path");
            entity.Property(e => e.ReferenceString).HasColumnName("reference_string");
        });

        modelBuilder.Entity<BillingMeterBackup>(entity =>
        {
            entity.HasKey(e => new { e.StripeCustomerId, e.MeterId, e.StartTime, e.EndTime }).HasName("billing_meter_backups_stripe_customer_id_meter_id_start_tim_key");

            entity.ToTable("billing_meter_backups");

            entity.HasIndex(e => new { e.StripeCustomerId, e.MeterId, e.StartTime, e.EndTime }, "billing_meter_backups_stripe_customer_id_meter_id_start_tim_idx");

            entity.Property(e => e.StripeCustomerId).HasColumnName("stripe_customer_id");
            entity.Property(e => e.MeterId).HasColumnName("meter_id");
            entity.Property(e => e.StartTime)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("start_time");
            entity.Property(e => e.EndTime)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("end_time");
            entity.Property(e => e.AggregatedValue).HasColumnName("aggregated_value");
            entity.Property(e => e.EventName).HasColumnName("event_name");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
        });

        modelBuilder.Entity<LlmSchema>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("llm_schemas_pkey");

            entity.ToTable("llm_schemas");

            entity.HasIndex(e => new { e.ProjectId, e.Name }, "llm_schemas_project_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Schema)
                .HasColumnType("json")
                .HasColumnName("schema");

            entity.HasOne(d => d.Project).WithMany(p => p.LlmSchema)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("llm_schemas_project_id_fkey");
        });

        modelBuilder.Entity<LlmTool>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("llm_tools_pkey");

            entity.ToTable("llm_tools");

            entity.HasIndex(e => new { e.ProjectId, e.Name }, "llm_tools_project_id_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Parameters)
                .HasColumnType("json")
                .HasColumnName("parameters");

            entity.HasOne(d => d.Project).WithMany(p => p.LlmTool)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("llm_tools_project_id_fkey");
        });

        modelBuilder.Entity<Dashboard>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("dashboards_pkey");

            entity.ToTable("dashboards");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Definition)
                .HasColumnType("jsonb")
                .HasColumnName("definition");
            entity.Property(e => e.Filters)
                .ValueGeneratedNever()
                .HasDefaultValue("[]")
                .HasColumnType("jsonb")
                .HasColumnName("filters");
            entity.Property(e => e.DefaultDateRange).HasColumnName("default_date_range");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.DashboardCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("dashboards_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.DashboardUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("dashboards_updated_by_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.Dashboard)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("dashboards_project_id_fkey");
        });

        modelBuilder.Entity<DashboardWidget>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("dashboard_widgets_pkey");

            entity.ToTable("dashboard_widgets");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.View).HasColumnName("view");
            entity.Property(e => e.Dimensions)
                .HasColumnType("jsonb")
                .HasColumnName("dimensions");
            entity.Property(e => e.Metrics)
                .HasColumnType("jsonb")
                .HasColumnName("metrics");
            entity.Property(e => e.Filters)
                .HasColumnType("jsonb")
                .HasColumnName("filters");
            entity.Property(e => e.ChartType).HasColumnName("chart_type");
            entity.Property(e => e.ChartConfig)
                .HasColumnType("jsonb")
                .HasColumnName("chart_config");
            entity.Property(e => e.MinVersion)
                .ValueGeneratedNever()
                .HasDefaultValue(1)
                .HasColumnName("min_version");
            entity.Property(e => e.Definition)
                .HasColumnType("jsonb")
                .HasColumnName("definition");
            entity.Property(e => e.Revision)
                .ValueGeneratedNever()
                .HasDefaultValue(0)
                .HasColumnName("revision");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.DashboardWidgetsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("dashboard_widgets_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.DashboardWidgetsUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("dashboard_widgets_updated_by_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.DashboardWidget)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("dashboard_widgets_project_id_fkey");
        });

        modelBuilder.Entity<TableViewPreset>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("table_view_presets_pkey");

            entity.ToTable("table_view_presets");

            entity.HasIndex(e => new { e.ProjectId, e.TableName, e.Name }, "table_view_presets_project_id_table_name_name_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.TableName).HasColumnName("table_name");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.Filters)
                .HasColumnType("jsonb")
                .HasColumnName("filters");
            entity.Property(e => e.ColumnOrder)
                .HasColumnType("jsonb")
                .HasColumnName("column_order");
            entity.Property(e => e.ColumnVisibility)
                .HasColumnType("jsonb")
                .HasColumnName("column_visibility");
            entity.Property(e => e.SearchQuery).HasColumnName("search_query");
            entity.Property(e => e.OrderBy)
                .HasColumnType("jsonb")
                .HasColumnName("order_by");

            entity.HasOne(d => d.Project).WithMany(p => p.TableViewPreset)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("table_view_presets_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.TableViewPresetCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("table_view_presets_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.TableViewPresetUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("table_view_presets_updated_by_fkey");
        });

        modelBuilder.Entity<SessionView>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("session_views_pkey");

            entity.ToTable("session_views");

            entity.HasAlternateKey(e => new { e.ProjectId, e.Id }).HasName("session_views_project_id_id_key");

            entity.Property(e => e.Ownership)
                .ValueGeneratedNever()
                .HasDefaultValue(SessionViewOwnership.Project)
                .HasColumnName("ownership");
            entity.Property(e => e.IsPinnedByDefaultForProject)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_pinned_by_default_for_project");
            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Filters)
                .HasColumnType("jsonb")
                .HasColumnName("filters");
            entity.Property(e => e.ViewMode).HasColumnName("view_mode");
            entity.Property(e => e.UnmatchedTraces).HasColumnName("unmatched_traces");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.SessionViews)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("session_views_project_id_fkey");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.SessionViewsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("session_views_created_by_fkey");
        });

        modelBuilder.Entity<SessionViewPinOverride>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("session_view_pin_overrides_pkey");

            entity.ToTable("session_view_pin_overrides");

            entity.HasIndex(e => e.UserId, "session_view_pin_overrides_user_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.ViewId }, "session_view_pin_overrides_project_id_view_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.UserId, e.ViewId }, "session_view_pin_overrides_project_id_user_id_view_id_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ViewId).HasColumnName("view_id");
            entity.Property(e => e.IsPinned)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("is_pinned");
            entity.Property(e => e.Position).HasColumnName("position");

            entity.HasOne(d => d.Project).WithMany(p => p.SessionViewPinOverrides)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("session_view_pin_overrides_project_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.SessionViewPinOverrides)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("session_view_pin_overrides_user_id_fkey");

            entity.HasOne(d => d.View).WithMany(p => p.Pins)
                .HasPrincipalKey(p => new { p.ProjectId, p.Id })
                .HasForeignKey(d => new { d.ProjectId, d.ViewId })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("session_view_pin_overrides_project_id_view_id_fkey");
        });

        modelBuilder.Entity<DefaultView>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("default_views_pkey");

            entity.ToTable("default_views");

            entity.HasIndex(e => new { e.ProjectId, e.ViewName }, "default_views_project_id_view_name_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ViewName).HasColumnName("view_name");
            entity.Property(e => e.ViewId).HasColumnName("view_id");

            entity.HasOne(d => d.Project).WithMany(p => p.DefaultView)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("default_views_project_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.DefaultViews)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("default_views_user_id_fkey");
        });

        modelBuilder.Entity<Action>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("actions_pkey");

            entity.ToTable("actions");

            entity.HasIndex(e => e.ProjectId, "actions_project_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.Config)
                .HasColumnType("jsonb")
                .HasColumnName("config");

            entity.HasOne(d => d.Project).WithMany(p => p.Actions)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("actions_project_id_fkey");
        });

        modelBuilder.Entity<Trigger>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("triggers_pkey");

            entity.ToTable("triggers");

            entity.HasIndex(e => e.ProjectId, "triggers_project_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.EventSource).HasColumnName("eventSource");
            entity.Property(e => e.EventActions).HasColumnName("eventActions");
            entity.Property(e => e.Filter)
                .HasColumnType("jsonb")
                .HasColumnName("filter");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(JobConfigState.Active)
                .HasColumnName("status");

            entity.HasOne(d => d.Project).WithMany(p => p.Triggers)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("triggers_project_id_fkey");
        });

        modelBuilder.Entity<Automation>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("automations_pkey");

            entity.ToTable("automations");

            entity.HasIndex(e => new { e.ProjectId, e.ActionId, e.TriggerId }, "automations_project_id_action_id_trigger_id_idx");

            entity.HasIndex(e => new { e.ProjectId, e.Name }, "automations_project_id_name_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.TriggerId).HasColumnName("trigger_id");
            entity.Property(e => e.ActionId).HasColumnName("action_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");

            entity.HasOne(d => d.Trigger).WithMany(p => p.Automations)
                .HasForeignKey(d => d.TriggerId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automations_trigger_id_fkey");

            entity.HasOne(d => d.Action).WithMany(p => p.Automations)
                .HasForeignKey(d => d.ActionId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automations_action_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.Automation)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automations_project_id_fkey");
        });

        modelBuilder.Entity<AutomationExecution>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("automation_executions_pkey");

            entity.ToTable("automation_executions");

            entity.HasIndex(e => e.TriggerId, "automation_executions_trigger_id_idx");

            entity.HasIndex(e => e.ActionId, "automation_executions_action_id_idx");

            entity.HasIndex(e => e.ProjectId, "automation_executions_project_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.SourceId).HasColumnName("source_id");
            entity.Property(e => e.AutomationId).HasColumnName("automation_id");
            entity.Property(e => e.TriggerId).HasColumnName("trigger_id");
            entity.Property(e => e.ActionId).HasColumnName("action_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(ActionExecutionStatus.Pending)
                .HasColumnName("status");
            entity.Property(e => e.Input)
                .HasColumnType("jsonb")
                .HasColumnName("input");
            entity.Property(e => e.Output)
                .HasColumnType("jsonb")
                .HasColumnName("output");
            entity.Property(e => e.StartedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("started_at");
            entity.Property(e => e.FinishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("finished_at");
            entity.Property(e => e.Error).HasColumnName("error");

            entity.HasOne(d => d.Automation).WithMany(p => p.AutomationExecution)
                .HasForeignKey(d => d.AutomationId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automation_executions_automation_id_fkey");

            entity.HasOne(d => d.Trigger).WithMany(p => p.AutomationExecutions)
                .HasForeignKey(d => d.TriggerId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automation_executions_trigger_id_fkey");

            entity.HasOne(d => d.Action).WithMany(p => p.AutomationExecutions)
                .HasForeignKey(d => d.ActionId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automation_executions_action_id_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.AutomationExecutions)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("automation_executions_project_id_fkey");
        });

        modelBuilder.Entity<Monitor>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("monitors_pkey");

            entity.ToTable("monitors");

            entity.HasIndex(e => e.ProjectId, "monitors_project_id_idx");

            entity.HasIndex(e => e.SchedulerBatchId, "monitors_scheduler_batch_id_idx");

            entity.HasIndex(e => new { e.NextRunAt, e.SchedulerBatchId }, "monitors_scheduler_tick_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.View).HasColumnName("view");
            entity.Property(e => e.Filters)
                .HasColumnType("jsonb")
                .HasColumnName("filters");
            entity.Property(e => e.Metric)
                .HasColumnType("jsonb")
                .HasColumnName("metric");
            entity.Property(e => e.WindowMs).HasColumnName("window_ms");
            entity.Property(e => e.CadenceMs).HasColumnName("cadence_ms");
            entity.Property(e => e.ThresholdOperator).HasColumnName("threshold_operator");
            entity.Property(e => e.AlertThreshold)
                .HasPrecision(65, 30)
                .HasColumnName("alert_threshold");
            entity.Property(e => e.WarningThreshold)
                .HasPrecision(65, 30)
                .HasColumnName("warning_threshold");
            entity.Property(e => e.Severity)
                .ValueGeneratedNever()
                .HasDefaultValue(MonitorSeverity.Unknown)
                .HasColumnName("severity");
            entity.Property(e => e.SeverityChangedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("severity_changed_at");
            entity.Property(e => e.NoData)
                .HasColumnType("jsonb")
                .HasColumnName("no_data");
            entity.Property(e => e.Renotify)
                .HasColumnType("jsonb")
                .HasColumnName("renotify");
            entity.Property(e => e.NotifyOnRecovery)
                .ValueGeneratedNever()
                .HasDefaultValue(true)
                .HasColumnName("notify_on_recovery");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(MonitorStatus.Active)
                .HasColumnName("status");
            entity.Property(e => e.SchedulerBatchId).HasColumnName("scheduler_batch_id");
            entity.Property(e => e.NextRunAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("next_run_at");
            entity.Property(e => e.LastPublishedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_published_at");
            entity.Property(e => e.LastClaimedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_claimed_at");
            entity.Property(e => e.LastCompletedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("last_completed_at");
            entity.Property(e => e.Name).HasColumnName("name");
            entity.Property(e => e.Tags)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("tags");
            entity.Property(e => e.TriggerIds)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("trigger_ids");
            entity.Property(e => e.AlertedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("alerted_at");

            entity.HasOne(d => d.CreatedByUser).WithMany(p => p.MonitorsCreated)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("monitors_created_by_fkey");

            entity.HasOne(d => d.UpdatedByUser).WithMany(p => p.MonitorsUpdated)
                .HasForeignKey(d => d.UpdatedBy)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("monitors_updated_by_fkey");

            entity.HasOne(d => d.Project).WithMany(p => p.Monitors)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("monitors_project_id_fkey");
        });

        modelBuilder.Entity<SlackIntegration>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("slack_integrations_pkey");

            entity.ToTable("slack_integrations");

            entity.HasIndex(e => e.ProjectId, "slack_integrations_project_id_key").IsUnique();

            entity.HasIndex(e => e.TeamId, "slack_integrations_team_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.TeamId).HasColumnName("team_id");
            entity.Property(e => e.TeamName).HasColumnName("team_name");
            entity.Property(e => e.BotToken).HasColumnName("bot_token");
            entity.Property(e => e.BotUserId).HasColumnName("bot_user_id");
            entity.Property(e => e.InstallerUserId).HasColumnName("installer_user_id");
            entity.Property(e => e.InstallerSlackUserId).HasColumnName("installer_slack_user_id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithOne(p => p.SlackIntegration)
                .HasForeignKey<SlackIntegration>(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("slack_integrations_project_id_fkey");
        });

        modelBuilder.Entity<PendingDeletion>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("pending_deletions_pkey");

            entity.ToTable("pending_deletions");

            entity.HasIndex(e => new { e.ProjectId, e.Object, e.IsDeleted, e.ObjectId, e.Id }, "pending_deletions_project_id_object_is_deleted_object_id_id_idx");

            entity.HasIndex(e => new { e.ObjectId, e.Object }, "pending_deletions_object_id_object_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Object).HasColumnName("object");
            entity.Property(e => e.ObjectId).HasColumnName("object_id");
            entity.Property(e => e.IsDeleted)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("is_deleted");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.PendingDeletion)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("pending_deletions_project_id_fkey");
        });

        modelBuilder.Entity<Survey>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("surveys_pkey");

            entity.ToTable("surveys");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.SurveyName).HasColumnName("survey_name");
            entity.Property(e => e.Response)
                .HasColumnType("jsonb")
                .HasColumnName("response");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.UserEmail).HasColumnName("user_email");
            entity.Property(e => e.OrgId).HasColumnName("org_id");

            entity.HasOne(d => d.Org).WithMany(p => p.Surveys)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("surveys_org_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.Surveys)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("surveys_user_id_fkey");
        });

        modelBuilder.Entity<CloudSpendAlert>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("cloud_spend_alerts_pkey");

            entity.ToTable("cloud_spend_alerts");

            entity.HasIndex(e => e.OrgId, "cloud_spend_alerts_org_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.OrgId).HasColumnName("org_id");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.Threshold)
                .HasPrecision(65, 30)
                .HasColumnName("threshold");
            entity.Property(e => e.TriggeredAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("triggered_at");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Org).WithMany(p => p.CloudSpendAlerts)
                .HasForeignKey(d => d.OrgId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("cloud_spend_alerts_org_id_fkey");
        });

        modelBuilder.Entity<TopicClusteringRun>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("topic_clustering_runs_pkey");

            entity.ToTable("topic_clustering_runs");

            entity.HasIndex(e => new { e.ProjectId, e.FacetId, e.Status, e.FacetVersion, e.CreatedAt, e.Id }, "topic_clustering_runs_serving_map_idx").IsDescending(false, false, false, true, true, true);

            entity.HasIndex(e => new { e.ProjectId, e.RuleId, e.FacetId, e.Status }, "topic_clustering_runs_rule_serving_map_idx");

            entity.HasIndex(e => new { e.ProjectId, e.BatchActionId }, "topic_clustering_runs_project_id_batch_action_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.FacetId).HasColumnName("facet_id");
            entity.Property(e => e.FacetVersion).HasColumnName("facet_version");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue("pending")
                .HasColumnName("status");
            entity.Property(e => e.Config)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("config");
            entity.Property(e => e.Error).HasColumnName("error");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasPrecision(3)
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcConverter>()
                .HasColumnName("created_at");
            entity.Property(e => e.StartedAt)
                .HasPrecision(3)
                .HasConversion<UtcConverter>()
                .HasColumnName("started_at");
            entity.Property(e => e.FinishedAt)
                .HasPrecision(3)
                .HasConversion<UtcConverter>()
                .HasColumnName("finished_at");
            entity.Property(e => e.TopicVersionIds)
                .ValueGeneratedNever()
                .HasDefaultValue(new List<string>())
                .HasColumnName("topic_version_ids");
            entity.Property(e => e.RuleId).HasColumnName("rule_id");
            entity.Property(e => e.BatchActionId).HasColumnName("batch_action_id");

            entity.HasOne(d => d.Project).WithMany(p => p.TopicClusteringRuns)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("topic_clustering_runs_project_id_fkey");

            entity.HasOne(d => d.Facet).WithMany(p => p.TopicClusteringRuns)
                .HasPrincipalKey(p => new { p.EvaluatorId, p.Version })
                .HasForeignKey(d => new { d.FacetId, d.FacetVersion })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("topic_clustering_runs_facet_id_facet_version_fkey");
        });

        modelBuilder.Entity<EncryptionKey>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("encryption_keys_pkey");

            entity.ToTable("encryption_keys");

            entity.HasIndex(e => e.Version, "encryption_keys_version_key").IsUnique();

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.WrappedKey).HasColumnName("wrapped_key");
            entity.Property(e => e.Provider).HasColumnName("provider");
            entity.Property(e => e.KekRef).HasColumnName("kek_ref");
            entity.Property(e => e.Status)
                .ValueGeneratedNever()
                .HasDefaultValue(EncryptionKeyStatus.Active)
                .HasColumnName("status");
        });

        modelBuilder.Entity<Report>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("reports_pkey");

            entity.ToTable("reports");

            entity.HasIndex(e => new { e.ProjectId, e.OwnerId }, "reports_project_id_owner_id_idx");

            entity.Property(e => e.Id)
                .HasValueGenerator<CuidGenerator>()
                .HasColumnName("id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.OwnerId).HasColumnName("owner_id");
            entity.Property(e => e.Visibility)
                .ValueGeneratedNever()
                .HasDefaultValue(ReportVisibility.Private)
                .HasColumnName("visibility");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.CreatedAt)
                .HasValueGenerator<UtcNowGenerator>()
                .HasDefaultValueSql("CURRENT_TIMESTAMP")
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("created_at");
            entity.Property(e => e.UpdatedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.Project).WithMany(p => p.Reports)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("reports_project_id_fkey");

            entity.HasOne(d => d.Owner).WithMany(p => p.Reports)
                .HasForeignKey(d => d.OwnerId)
                .OnDelete(DeleteBehavior.SetNull)
                .HasConstraintName("reports_owner_id_fkey");
        });

        modelBuilder.Entity<ReportVersion>(entity =>
        {
            entity.HasKey(e => new { e.ReportId, e.Version }).HasName("report_versions_pkey");

            entity.ToTable("report_versions");

            entity.Property(e => e.ReportId).HasColumnName("report_id");
            entity.Property(e => e.Version).HasColumnName("version");
            entity.Property(e => e.AuthorId).HasColumnName("author_id");
            entity.Property(e => e.EditedAt)
                .HasConversion<UtcClockConverter>()
                .HasColumnType("timestamp(3) without time zone")
                .HasColumnName("edited_at");
            entity.Property(e => e.Layout)
                .ValueGeneratedNever()
                .HasDefaultValue("{\"kind\":\"default\"}")
                .HasColumnType("jsonb")
                .HasColumnName("layout");

            entity.HasOne(d => d.Report).WithMany(p => p.Versions)
                .HasForeignKey(d => d.ReportId)
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("report_versions_report_id_fkey");
        });

        modelBuilder.Entity<ReportVersionDocument>(entity =>
        {
            entity.HasKey(e => new { e.ReportId, e.Version, e.DocumentId }).HasName("report_version_documents_pkey");

            entity.ToTable("report_version_documents");

            entity.HasIndex(e => new { e.ReportId, e.DocumentId, e.Version }, "report_version_documents_report_id_document_id_report_versi_idx").IsDescending(false, false, true);

            entity.Property(e => e.ReportId).HasColumnName("report_id");
            entity.Property(e => e.DocumentId).HasColumnName("document_id");
            entity.Property(e => e.Version).HasColumnName("report_version");
            entity.Property(e => e.Title).HasColumnName("title");
            entity.Property(e => e.Properties)
                .ValueGeneratedNever()
                .HasDefaultValue("{}")
                .HasColumnType("jsonb")
                .HasColumnName("properties");
            entity.Property(e => e.Blocks)
                .HasColumnType("jsonb")
                .HasColumnName("blocks");
            entity.Property(e => e.Deleted)
                .ValueGeneratedNever()
                .HasDefaultValue(false)
                .HasColumnName("deleted");

            entity.HasOne(d => d.ReportVersion).WithMany(p => p.Documents)
                .HasForeignKey(d => new { d.ReportId, d.Version })
                .OnDelete(DeleteBehavior.Cascade)
                .HasConstraintName("report_version_documents_report_id_report_version_fkey");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);

    public override int SaveChanges(bool acceptAllChangesOnSuccess)
    {
        StampUpdatedAt();
        return base.SaveChanges(acceptAllChangesOnSuccess);
    }

    public override Task<int> SaveChangesAsync(bool acceptAllChangesOnSuccess, CancellationToken cancellationToken = default)
    {
        StampUpdatedAt();
        return base.SaveChangesAsync(acceptAllChangesOnSuccess, cancellationToken);
    }

    private void StampUpdatedAt()
    {
        var now = DateTime.UtcNow;
        foreach (var entry in ChangeTracker.Entries<User>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Organization>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Project>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<RoleAssignment>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayConfig>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayAiConnection>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewaySpendLimit>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayGuardrail>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayPolicy>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayVirtualModel>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayMcpServer>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<GatewayMcpUserCredential>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<HaloAutomation>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<InAppAgentConversation>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<InAppAgentRun>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<InAppAgentPendingToolApproval>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<LlmApiKeys>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<OrganizationMembership>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Group>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<ProjectMembership>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<MembershipInvitation>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<TraceSession>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<ScoreConfig>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<AnnotationQueue>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<AnnotationQueueItem>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<AnnotationQueueAssignment>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Dataset>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DatasetItem>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DatasetRuns>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Comment>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<NotificationPreference>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Prompt>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<PromptDependency>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<PromptProtectedLabels>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Skill>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Model>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Price>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<PricingTier>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<AuditLog>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<EvalTemplate>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Evaluator>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<FacetEvaluatorOutputConfig>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<JobConfiguration>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<EvaluationRule>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<TracingReadinessSettings>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<EvaluationRuleEvaluatorAssignment>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<JobExecution>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DefaultLlmModel>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<TopicConfig>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<SsoConfig>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<VerifiedDomain>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<BlobStorageIntegration>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<ExternalMediaStorageIntegration>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<WebCalloutEndpoint>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<BatchExport>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<BatchAction>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Media>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<TraceMedia>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<ObservationMedia>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DatasetItemMedia>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<BillingMeterBackup>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<LlmSchema>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<LlmTool>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Dashboard>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DashboardWidget>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<TableViewPreset>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<SessionView>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<DefaultView>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Action>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Trigger>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<AutomationExecution>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Monitor>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<SlackIntegration>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<PendingDeletion>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<CloudSpendAlert>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<EncryptionKey>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }

        foreach (var entry in ChangeTracker.Entries<Report>())
        {
            if ((entry.State == EntityState.Added && entry.Entity.UpdatedAt == default)
                || (entry.State == EntityState.Modified && !entry.Property(e => e.UpdatedAt).IsModified))
            {
                entry.Entity.UpdatedAt = now;
            }
        }
    }
}

file sealed class CuidGenerator : ValueGenerator<string>
{
    public override bool GeneratesTemporaryValues => false;

#pragma warning disable VISLIB0001
    public override string Next(EntityEntry entry) => Cuid.NewCuid().ToString();
#pragma warning restore VISLIB0001
}

file sealed class UtcNowGenerator : ValueGenerator<DateTime>
{
    public override bool GeneratesTemporaryValues => false;

    public override DateTime Next(EntityEntry entry) => DateTime.UtcNow;
}

file sealed class UuidV4StringGenerator : ValueGenerator<string>
{
    public override bool GeneratesTemporaryValues => false;

    public override string Next(EntityEntry entry) => Guid.NewGuid().ToString();
}

file sealed class UtcClockConverter : ValueConverter<DateTime, DateTime>
{
    public UtcClockConverter()
        : base(v => DateTime.SpecifyKind(v.Kind == DateTimeKind.Local ? v.ToUniversalTime() : v, DateTimeKind.Unspecified), v => DateTime.SpecifyKind(v, DateTimeKind.Utc))
    {
    }
}

file sealed class UtcConverter : ValueConverter<DateTime, DateTime>
{
    public UtcConverter()
        : base(v => DateTime.SpecifyKind(v.Kind == DateTimeKind.Local ? v.ToUniversalTime() : v, DateTimeKind.Utc), v => v)
    {
    }
}

#pragma warning disable NPG9001
file sealed class WideNumericResolverFactory : PgTypeInfoResolverFactory
{
    public override IPgTypeInfoResolver CreateResolver() => new Resolver(false);

    public override IPgTypeInfoResolver CreateArrayResolver() => new Resolver(true);

    private sealed class Resolver : IPgTypeInfoResolver
    {
        private readonly TypeInfoMappingCollection _mappings = new();

        public Resolver(bool arrays)
        {
            _mappings.AddStructType<decimal>("pg_catalog.numeric", static (options, mapping, _) => mapping.CreateInfo(options, new WideNumericConverter()), isDefault: true);
            if (arrays)
            {
                _mappings.AddStructArrayType<decimal>("pg_catalog.numeric");
            }
        }

        public PgTypeInfo? GetTypeInfo(Type? type, DataTypeName? dataTypeName, PgSerializerOptions options) => _mappings.Find(type, dataTypeName, options);
    }
}

file sealed class WideNumericConverter : PgBufferedConverter<decimal>
{
    // The largest 96-bit integer, which is what a decimal holds its digits in.
    private static readonly BigInteger MaxMantissa = (BigInteger.One << 96) - 1;

    public override bool CanConvert(DataFormat format, out BufferRequirements bufferRequirements)
    {
        bufferRequirements = BufferRequirements.Value;
        return format is DataFormat.Binary;
    }

    public override Size GetSize(SizeContext context, decimal value, ref object? writeState) => 8 + (2 * Digits(value, out _).Count);

    // A numeric on the wire: the number of base-10000 digits, the weight of the first of them, the
    // sign, the number of decimal places the value is shown with, and the digits.
    protected override decimal ReadCore(PgReader reader)
    {
        var count = reader.ReadInt16();
        var weight = reader.ReadInt16();
        var sign = reader.ReadUInt16();
        var scale = Math.Min((int)reader.ReadInt16(), 28);
        if (sign is not (0x0000 or 0x4000))
        {
            throw new InvalidCastException("Numeric NaN and Infinity are not supported by System.Decimal");
        }

        var mantissa = BigInteger.Zero;
        for (var i = 0; i < count; i++)
        {
            mantissa = (mantissa * 10000) + reader.ReadInt16();
        }

        // The value as an integer of that many decimal places, rounded half up where it has more.
        var shift = ((weight + 1 - count) * 4) + scale;
        mantissa = shift >= 0 ? mantissa * BigInteger.Pow(10, shift) : Rounded(mantissa, BigInteger.Pow(10, -shift));
        while (mantissa > MaxMantissa && scale > 0)
        {
            mantissa = Rounded(mantissa, 10);
            scale--;
        }

        if (mantissa > MaxMantissa)
        {
            throw new OverflowException("Numeric value does not fit in a System.Decimal");
        }

        return new decimal((int)(uint)(mantissa & uint.MaxValue), (int)(uint)((mantissa >> 32) & uint.MaxValue), (int)(uint)(mantissa >> 64), sign == 0x4000, (byte)scale);
    }

    protected override void WriteCore(PgWriter writer, decimal value)
    {
        var digits = Digits(value, out var weight);
        writer.WriteInt16((short)digits.Count);
        writer.WriteInt16(weight);
        writer.WriteInt16((short)(value < 0 ? 0x4000 : 0x0000));
        writer.WriteInt16((short)value.Scale);
        foreach (var digit in digits)
        {
            writer.WriteInt16(digit);
        }
    }

    private static BigInteger Rounded(BigInteger value, BigInteger divisor)
    {
        var quotient = BigInteger.DivRem(value, divisor, out var remainder);
        return remainder * 2 >= divisor ? quotient + 1 : quotient;
    }

    // The base-10000 digits of a decimal, the first one first, without the zeros that end them.
    private static List<short> Digits(decimal value, out short weight)
    {
        Span<int> bits = stackalloc int[4];
        decimal.GetBits(value, bits);
        var padding = (4 - (value.Scale % 4)) % 4;
        var mantissa = ((((BigInteger)(uint)bits[2]) << 64) | (((BigInteger)(uint)bits[1]) << 32) | (uint)bits[0]) * BigInteger.Pow(10, padding);
        var digits = new List<short>();
        while (!mantissa.IsZero)
        {
            mantissa = BigInteger.DivRem(mantissa, 10000, out var digit);
            digits.Add((short)digit);
        }

        weight = (short)(digits.Count == 0 ? 0 : digits.Count - ((value.Scale + padding) / 4) - 1);
        var zeros = 0;
        while (zeros < digits.Count && digits[zeros] == 0)
        {
            zeros++;
        }

        digits.RemoveRange(0, zeros);
        digits.Reverse();
        return digits;
    }
}
#pragma warning restore NPG9001
