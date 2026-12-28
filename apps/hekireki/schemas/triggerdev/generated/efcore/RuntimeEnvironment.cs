#nullable enable

using System;
using System.Collections.Generic;

namespace Trigger.Models;

public partial class RuntimeEnvironment
{
    public virtual EnvironmentEncryptionPolicy? EncryptionPolicy { get; set; }

    public virtual ICollection<EnvironmentEncryptionKey> EncryptionKeys { get; set; } = new List<EnvironmentEncryptionKey>();

    public string Id { get; set; } = null!;

    public string Slug { get; set; } = null!;

    public string? ApiKey { get; set; }

    /// <summary>
    /// Non-null prevents the root API key from being returned to users.
    /// </summary>
    public DateTime? RootApiKeyHiddenAt { get; set; }

    /// <summary>
    /// Non-null disables automatic root key injection into new deployed attempts.
    /// </summary>
    public DateTime? RootKeyInjectionDisabledAt { get; set; }

    /// <summary>
    /// Public ES256 JWK that verifies the environment's server-signed public JWTs.
    /// </summary>
    public string? PublicJwtVerificationKey { get; set; }

    /// <summary>
    /// The matching private key and the waitpoint callback secret, encrypted with the environment
    /// key. Created on first use together with `publicJwtVerificationKey`.
    /// </summary>
    public string? ServerSigningSecrets { get; set; }

    /// <summary>
    /// @deprecated was for v2
    /// </summary>
    public string PkApiKey { get; set; } = null!;

    public RuntimeEnvironmentType Type { get; set; } = RuntimeEnvironmentType.Development;

    /// <summary>
    /// If true, this environment has branches and is treated differently in the dashboard/API
    /// NB: this flag is NOT used for Development branches, instead (type, parentEnvironmentId) = (DEVELOPMENT, NULL) is used
    /// </summary>
    public bool IsBranchableEnvironment { get; set; } = false;

    public string? BranchName { get; set; }

    public virtual RuntimeEnvironment? ParentEnvironment { get; set; }

    public string? ParentEnvironmentId { get; set; }

    public virtual ICollection<RuntimeEnvironment> ChildEnvironments { get; set; } = new List<RuntimeEnvironment>();

    /// <summary>
    /// Only configured on the PREVIEW root. Null disables automatic archiving.
    /// </summary>
    public int? PreviewAutoArchiveAfterDays { get; set; }

    public List<string>? PreviewAutoArchiveExcludedBranches { get; set; } = new List<string>();

    /// <summary>
    /// Durable per-project cleanup progress. Null next-check disables scheduling.
    /// </summary>
    public DateTime? PreviewAutoArchiveNextCheckAt { get; set; }

    public DateTime? PreviewAutoArchiveCursorCreatedAt { get; set; }

    public string? PreviewAutoArchiveCursorId { get; set; }

    public string? Git { get; set; }

    /// <summary>
    /// When set API calls will fail
    /// </summary>
    public DateTime? ArchivedAt { get; set; }

    /// <summary>
    /// A memorable code for the environment
    /// </summary>
    public string Shortcode { get; set; } = null!;

    public int MaximumConcurrencyLimit { get; set; } = 5;

    public decimal ConcurrencyLimitBurstFactor { get; set; } = 2m;

    public bool Paused { get; set; } = false;

    public EnvironmentPauseSource? PauseSource { get; set; }

    public bool AutoEnableInternalSources { get; set; } = true;

    public virtual Organization Organization { get; set; } = null!;

    public string OrganizationId { get; set; } = null!;

    public virtual Project Project { get; set; } = null!;

    public string ProjectId { get; set; } = null!;

    public virtual OrgMember? OrgMember { get; set; }

    public string? OrgMemberId { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    /// <summary>
    /// Allows us to customize the built-in environment variables for a specific environment, like TRIGGER_OTEL_SPAN_ATTRIBUTE_VALUE_LENGTH_LIMIT
    /// </summary>
    public string? BuiltInEnvironmentVariableOverrides { get; set; }

    /// <summary>
    /// The skew protection thresholds: { environment?: T, tasks?: { &lt;task id&gt;: T } } with
    /// T = { version, setAt, setBy? }. Null when none is set. A session on a version before its
    /// threshold (the higher of the environment's and its task's) moves to the current deployment
    /// the next time it's used. Read on every session append, through the authenticated environment.
    /// </summary>
    public string? SkewProtectionThresholds { get; set; }

    public virtual ICollection<SkewProtectionThresholdChange> SkewProtectionThresholdChanges { get; set; } = new List<SkewProtectionThresholdChange>();

    public string? TunnelId { get; set; }

    public virtual ICollection<BackgroundWorker> BackgroundWorkers { get; set; } = new List<BackgroundWorker>();

    public virtual ICollection<BackgroundWorkerTask> BackgroundWorkerTasks { get; set; } = new List<BackgroundWorkerTask>();

    public virtual ICollection<TaskRun> TaskRuns { get; set; } = new List<TaskRun>();

    public virtual ICollection<TaskQueue> TaskQueues { get; set; } = new List<TaskQueue>();

    public virtual ICollection<EnvironmentVariableValue> EnvironmentVariableValues { get; set; } = new List<EnvironmentVariableValue>();

    public virtual ICollection<EnvironmentVariableIgnore> EnvironmentVariableIgnores { get; set; } = new List<EnvironmentVariableIgnore>();

    public virtual ICollection<Checkpoint> Checkpoints { get; set; } = new List<Checkpoint>();

    public virtual ICollection<WorkerDeployment> WorkerDeployments { get; set; } = new List<WorkerDeployment>();

    public virtual ICollection<WorkerDeploymentPromotion> WorkerDeploymentPromotions { get; set; } = new List<WorkerDeploymentPromotion>();

    public virtual ICollection<TaskRunAttempt> TaskRunAttempts { get; set; } = new List<TaskRunAttempt>();

    public virtual ICollection<CheckpointRestoreEvent> CheckpointRestoreEvent { get; set; } = new List<CheckpointRestoreEvent>();

    public virtual ICollection<TaskScheduleInstance> TaskScheduleInstances { get; set; } = new List<TaskScheduleInstance>();

    public virtual ICollection<ProjectAlert> Alerts { get; set; } = new List<ProjectAlert>();

    public virtual ICollection<RuntimeEnvironmentSession> Sessions { get; set; } = new List<RuntimeEnvironmentSession>();

    public virtual RuntimeEnvironmentSession? CurrentSession { get; set; }

    public string? CurrentSessionId { get; set; }

    public virtual ICollection<TaskRunNumberCounter> TaskRunNumberCounter { get; set; } = new List<TaskRunNumberCounter>();

    public virtual ICollection<TaskRunCheckpoint> TaskRunCheckpoints { get; set; } = new List<TaskRunCheckpoint>();

    public virtual ICollection<Waitpoint> Waitpoints { get; set; } = new List<Waitpoint>();

    public virtual ICollection<WorkerInstance> WorkerInstances { get; set; } = new List<WorkerInstance>();

    public virtual ICollection<WaitpointTag> WaitpointTags { get; set; } = new List<WaitpointTag>();

    public virtual ICollection<BulkActionGroup> BulkActionGroup { get; set; } = new List<BulkActionGroup>();

    public virtual ICollection<CustomerQuery> CustomerQueries { get; set; } = new List<CustomerQuery>();

    public virtual ICollection<Prompt> Prompts { get; set; } = new List<Prompt>();

    public virtual ICollection<PlaygroundConversation> PlaygroundConversations { get; set; } = new List<PlaygroundConversation>();

    public virtual ICollection<ErrorGroupState> ErrorGroupStates { get; set; } = new List<ErrorGroupState>();

    public virtual ICollection<TaskIdentifier> TaskIdentifiers { get; set; } = new List<TaskIdentifier>();

    public virtual ICollection<ApiKey> ApiKeys { get; set; } = new List<ApiKey>();

    public virtual ICollection<RevokedApiKey> RevokedApiKeys { get; set; } = new List<RevokedApiKey>();

    public virtual TrustedDeployEnvironment? TrustedDeployGrant { get; set; }
}
