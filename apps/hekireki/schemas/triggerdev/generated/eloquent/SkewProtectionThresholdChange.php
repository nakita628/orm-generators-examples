<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One row per change to a skew protection threshold (the environment's, or one task's): set,
 * moved or cleared. Written in the same transaction as the change. Read by the Deployments
 * History popover.
 *
 * @property string|null $taskIdentifier The task whose threshold changed. Null for the environment's threshold.
 * @property string $kind "set" | "cleared" | "cleared-by-rollback"
 * @property string $version The threshold version the row is about (for a clear, the version that was cleared).
 * @property string|null $currentVersion The current deployment's version when the change was made.
 * @property string $source "dashboard" | "api" | "rollback" | "migrated"
 */
class SkewProtectionThresholdChange extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'SkewProtectionThresholdChange';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'environmentId',
        'taskIdentifier',
        'kind',
        'version',
        'currentVersion',
        'source',
        'userId',
        'apiKeyName',
    ];

    public function environment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'environmentId');
    }
}