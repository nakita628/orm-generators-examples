<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * @property string|null $cliVersion CLI version that initiated the deploy, stamped at initialization or worker upload
 * @property string|null $templateKey Key of the microVM template prebuilt from this deployment's image, set when the builder succeeds
 * @property string|null $indexObjectKey Object key of the full index snapshot in the deployment index store. Set only after the upload succeeds.
 * @property string|null $indexSha256 sha256 hex of the snapshot's uncompressed JSON
 * @property mixed $buildEnvVars Encrypted build-time env vars for pre-bundled (fromBundle) deploys, as an
 * EncryptedSecretValue envelope. Kept for the redeploy window, then cleared by a sweep.
 * @property list<string> $syncSkippedEnvVars Names a variable sync in this deploy did not write, because builds cannot read them
 * @property DeploymentInitiatedByCredential|null $initiatedByCredential The kind of credential that started the deployment. Null when unknown.
 * @property string|null $supersededById The newer GitHub build that superseded this one while it was still queued
 */
class WorkerDeployment extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'WorkerDeployment';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'contentHash',
        'friendlyId',
        'shortCode',
        'version',
        'runtime',
        'runtimeVersion',
        'cliVersion',
        'imageReference',
        'imagePlatform',
        'templateKey',
        'indexObjectKey',
        'indexSha256',
        'indexFormatVersion',
        'externalBuildData',
        'buildServerMetadata',
        'buildEnvVars',
        'syncSkippedEnvVars',
        'status',
        'type',
        'projectId',
        'environmentId',
        'workerId',
        'triggeredById',
        'triggeredVia',
        'commitSHA',
        'externalId',
        'initiatedByCredential',
        'startedAt',
        'installedAt',
        'builtAt',
        'deployedAt',
        'failedAt',
        'errorData',
        'canceledAt',
        'canceledReason',
        'supersededById',
        'git',
    ];

    protected $attributes = [
        'imagePlatform' => 'linux/amd64',
        'status' => 'PENDING',
        'type' => 'V1',
    ];

    protected $casts = [
        'indexFormatVersion' => 'integer',
        'externalBuildData' => 'array',
        'buildServerMetadata' => 'array',
        'buildEnvVars' => 'array',
        'syncSkippedEnvVars' => AsPrismaList::class,
        'status' => WorkerDeploymentStatus::class,
        'type' => WorkerDeploymentType::class,
        'initiatedByCredential' => DeploymentInitiatedByCredential::class,
        'startedAt' => 'datetime',
        'installedAt' => 'datetime',
        'builtAt' => 'datetime',
        'deployedAt' => 'datetime',
        'failedAt' => 'datetime',
        'errorData' => 'array',
        'canceledAt' => 'datetime',
        'git' => 'array',
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }

    public function environment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'environmentId');
    }

    public function worker(): BelongsTo
    {
        return $this->belongsTo(BackgroundWorker::class, 'workerId');
    }

    public function triggeredBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'triggeredById');
    }

    public function promotions(): HasMany
    {
        return $this->hasMany(WorkerDeploymentPromotion::class, 'deploymentId');
    }

    public function machines(): HasMany
    {
        return $this->hasMany(WorkerDeploymentMachine::class, 'deploymentId');
    }

    public function alerts(): HasMany
    {
        return $this->hasMany(ProjectAlert::class, 'workerDeploymentId');
    }

    public function workerInstance(): HasMany
    {
        return $this->hasMany(WorkerInstance::class, 'deploymentId');
    }

    public function integrationDeployments(): HasMany
    {
        return $this->hasMany(IntegrationDeployment::class, 'deploymentId');
    }
}