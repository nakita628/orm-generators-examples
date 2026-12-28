<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Run-queue partition of each environment placed away from today's node (partition 0).
 * No row means partition 0, and so does a RETIRED row: routing ignores its `partition`.
 * A row is created by a unique insert and changed only by
 * compare-and-set on `epoch`.
 * No foreign keys: the row is written before its RuntimeEnvironment row exists, so the
 * environment is placed before its API key can reach any process. A row turns STABLE
 * only after its RuntimeEnvironment row exists. The re-apply job completes or rolls back
 * rows left in PLACING, including ones whose environment was never created.
 */
class RunQueuePlacement extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'RunQueuePlacement';

    protected $primaryKey = 'environmentId';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'environmentId',
        'organizationId',
        'partition',
        'epoch',
        'state',
        'reason',
    ];

    protected $attributes = [
        'epoch' => 1,
    ];

    protected $casts = [
        'partition' => 'integer',
        'epoch' => 'integer',
        'state' => RunQueuePlacementState::class,
        'reason' => RunQueuePlacementReason::class,
    ];
}