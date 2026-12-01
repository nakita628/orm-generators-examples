<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * The image of a machine from defineMachine() that a deployment built, and its microVM template
 *
 * @property string $machineId The id given to defineMachine(), e.g. "coding-box"
 * @property string $imageReference Pinned by digest
 * @property string|null $templateKey Key of the microVM template prebuilt from this image, set when the builder succeeds
 */
class WorkerDeploymentMachine extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'WorkerDeploymentMachine';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'deploymentId',
        'machineId',
        'imageReference',
        'templateKey',
    ];

    public function deployment(): BelongsTo
    {
        return $this->belongsTo(WorkerDeployment::class, 'deploymentId');
    }
}