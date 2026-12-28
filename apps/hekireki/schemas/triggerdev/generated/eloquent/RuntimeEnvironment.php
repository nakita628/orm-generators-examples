<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * @property \Carbon\CarbonInterface|null $rootApiKeyHiddenAt Non-null prevents the root API key from being returned to users.
 * @property \Carbon\CarbonInterface|null $rootKeyInjectionDisabledAt Non-null disables automatic root key injection into new deployed attempts.
 * @property mixed $publicJwtVerificationKey Public ES256 JWK that verifies the environment's server-signed public JWTs.
 * @property mixed $serverSigningSecrets The matching private key and the waitpoint callback secret, encrypted with the environment
 * key. Created on first use together with `publicJwtVerificationKey`.
 * @property string $pkApiKey @deprecated was for v2
 * @property bool $isBranchableEnvironment If true, this environment has branches and is treated differently in the dashboard/API
 * NB: this flag is NOT used for Development branches, instead (type, parentEnvironmentId) = (DEVELOPMENT, NULL) is used
 * @property int|null $previewAutoArchiveAfterDays Only configured on the PREVIEW root. Null disables automatic archiving.
 * @property \Carbon\CarbonInterface|null $previewAutoArchiveNextCheckAt Durable per-project cleanup progress. Null next-check disables scheduling.
 * @property \Carbon\CarbonInterface|null $archivedAt When set API calls will fail
 * @property string $shortcode A memorable code for the environment
 * @property mixed $builtInEnvironmentVariableOverrides Allows us to customize the built-in environment variables for a specific environment, like TRIGGER_OTEL_SPAN_ATTRIBUTE_VALUE_LENGTH_LIMIT
 * @property mixed $skewProtectionThresholds The skew protection thresholds: { environment?: T, tasks?: { <task id>: T } } with
 * T = { version, setAt, setBy? }. Null when none is set. A session on a version before its
 * threshold (the higher of the environment's and its task's) moves to the current deployment
 * the next time it's used. Read on every session append, through the authenticated environment.
 */
class RuntimeEnvironment extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'RuntimeEnvironment';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'slug',
        'apiKey',
        'rootApiKeyHiddenAt',
        'rootKeyInjectionDisabledAt',
        'publicJwtVerificationKey',
        'serverSigningSecrets',
        'pkApiKey',
        'type',
        'isBranchableEnvironment',
        'branchName',
        'parentEnvironmentId',
        'previewAutoArchiveAfterDays',
        'previewAutoArchiveExcludedBranches',
        'previewAutoArchiveNextCheckAt',
        'previewAutoArchiveCursorCreatedAt',
        'previewAutoArchiveCursorId',
        'git',
        'archivedAt',
        'shortcode',
        'maximumConcurrencyLimit',
        'concurrencyLimitBurstFactor',
        'paused',
        'pauseSource',
        'autoEnableInternalSources',
        'organizationId',
        'projectId',
        'orgMemberId',
        'builtInEnvironmentVariableOverrides',
        'skewProtectionThresholds',
        'tunnelId',
        'currentSessionId',
    ];

    protected $attributes = [
        'type' => 'DEVELOPMENT',
        'isBranchableEnvironment' => false,
        'maximumConcurrencyLimit' => 5,
        'concurrencyLimitBurstFactor' => '2',
        'paused' => false,
        'autoEnableInternalSources' => true,
    ];

    protected $casts = [
        'rootApiKeyHiddenAt' => 'datetime',
        'rootKeyInjectionDisabledAt' => 'datetime',
        'publicJwtVerificationKey' => 'array',
        'serverSigningSecrets' => 'array',
        'type' => RuntimeEnvironmentType::class,
        'isBranchableEnvironment' => 'boolean',
        'previewAutoArchiveAfterDays' => 'integer',
        'previewAutoArchiveExcludedBranches' => AsPrismaList::class,
        'previewAutoArchiveNextCheckAt' => 'datetime',
        'previewAutoArchiveCursorCreatedAt' => 'datetime',
        'git' => 'array',
        'archivedAt' => 'datetime',
        'maximumConcurrencyLimit' => 'integer',
        'concurrencyLimitBurstFactor' => AsDecimal::class,
        'paused' => 'boolean',
        'pauseSource' => EnvironmentPauseSource::class,
        'autoEnableInternalSources' => 'boolean',
        'builtInEnvironmentVariableOverrides' => 'array',
        'skewProtectionThresholds' => 'array',
    ];

    public function parentEnvironment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'parentEnvironmentId');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organizationId');
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }

    public function orgMember(): BelongsTo
    {
        return $this->belongsTo(OrgMember::class, 'orgMemberId');
    }

    public function currentSession(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironmentSession::class, 'currentSessionId');
    }

    public function encryptionPolicy(): HasOne
    {
        return $this->hasOne(EnvironmentEncryptionPolicy::class, 'environmentId');
    }

    public function trustedDeployGrant(): HasOne
    {
        return $this->hasOne(TrustedDeployEnvironment::class, 'runtimeEnvironmentId');
    }

    public function encryptionKeys(): HasMany
    {
        return $this->hasMany(EnvironmentEncryptionKey::class, 'environmentId');
    }

    public function childEnvironments(): HasMany
    {
        return $this->hasMany(RuntimeEnvironment::class, 'parentEnvironmentId');
    }

    public function skewProtectionThresholdChanges(): HasMany
    {
        return $this->hasMany(SkewProtectionThresholdChange::class, 'environmentId');
    }

    public function backgroundWorkers(): HasMany
    {
        return $this->hasMany(BackgroundWorker::class, 'runtimeEnvironmentId');
    }

    public function backgroundWorkerTasks(): HasMany
    {
        return $this->hasMany(BackgroundWorkerTask::class, 'runtimeEnvironmentId');
    }

    public function taskRuns(): HasMany
    {
        return $this->hasMany(TaskRun::class, 'runtimeEnvironmentId');
    }

    public function taskQueues(): HasMany
    {
        return $this->hasMany(TaskQueue::class, 'runtimeEnvironmentId');
    }

    public function environmentVariableValues(): HasMany
    {
        return $this->hasMany(EnvironmentVariableValue::class, 'environmentId');
    }

    public function environmentVariableIgnores(): HasMany
    {
        return $this->hasMany(EnvironmentVariableIgnore::class, 'environmentId');
    }

    public function checkpoints(): HasMany
    {
        return $this->hasMany(Checkpoint::class, 'runtimeEnvironmentId');
    }

    public function workerDeployments(): HasMany
    {
        return $this->hasMany(WorkerDeployment::class, 'environmentId');
    }

    public function workerDeploymentPromotions(): HasMany
    {
        return $this->hasMany(WorkerDeploymentPromotion::class, 'environmentId');
    }

    public function taskRunAttempts(): HasMany
    {
        return $this->hasMany(TaskRunAttempt::class, 'runtimeEnvironmentId');
    }

    public function CheckpointRestoreEvent(): HasMany
    {
        return $this->hasMany(CheckpointRestoreEvent::class, 'runtimeEnvironmentId');
    }

    public function taskScheduleInstances(): HasMany
    {
        return $this->hasMany(TaskScheduleInstance::class, 'environmentId');
    }

    public function alerts(): HasMany
    {
        return $this->hasMany(ProjectAlert::class, 'environmentId');
    }

    public function sessions(): HasMany
    {
        return $this->hasMany(RuntimeEnvironmentSession::class, 'environmentId');
    }

    public function taskRunNumberCounter(): HasMany
    {
        return $this->hasMany(TaskRunNumberCounter::class, 'environmentId');
    }

    public function taskRunCheckpoints(): HasMany
    {
        return $this->hasMany(TaskRunCheckpoint::class, 'runtimeEnvironmentId');
    }

    public function waitpoints(): HasMany
    {
        return $this->hasMany(Waitpoint::class, 'environmentId');
    }

    public function workerInstances(): HasMany
    {
        return $this->hasMany(WorkerInstance::class, 'environmentId');
    }

    public function waitpointTags(): HasMany
    {
        return $this->hasMany(WaitpointTag::class, 'environmentId');
    }

    public function BulkActionGroup(): HasMany
    {
        return $this->hasMany(BulkActionGroup::class, 'environmentId');
    }

    public function customerQueries(): HasMany
    {
        return $this->hasMany(CustomerQuery::class, 'environmentId');
    }

    public function prompts(): HasMany
    {
        return $this->hasMany(Prompt::class, 'runtimeEnvironmentId');
    }

    public function playgroundConversations(): HasMany
    {
        return $this->hasMany(PlaygroundConversation::class, 'runtimeEnvironmentId');
    }

    public function errorGroupStates(): HasMany
    {
        return $this->hasMany(ErrorGroupState::class, 'environmentId');
    }

    public function taskIdentifiers(): HasMany
    {
        return $this->hasMany(TaskIdentifier::class, 'runtimeEnvironmentId');
    }

    public function apiKeys(): HasMany
    {
        return $this->hasMany(ApiKey::class, 'runtime_environment_id');
    }

    public function revokedApiKeys(): HasMany
    {
        return $this->hasMany(RevokedApiKey::class, 'runtimeEnvironmentId');
    }
}