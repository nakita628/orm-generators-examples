<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Records of previously-valid API keys that are still accepted for authentication
 * during a grace window after rotation. Extend or end the grace period by updating `expiresAt`.
 *
 * @property \Carbon\CarbonInterface|null $quarantinedAt Set when the rotated key is known to be compromised. Until `expiresAt` it can only
 * trigger tasks, instead of keeping full access for the grace period.
 * @property \Carbon\CarbonInterface|null $lastUsedAt When a quarantined key was last used, so its owner can tell whether anything still uses it.
 * Written at most once a minute, and only while the key is quarantined.
 */
class RevokedApiKey extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'RevokedApiKey';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'apiKey',
        'runtimeEnvironmentId',
        'expiresAt',
        'quarantinedAt',
        'lastUsedAt',
    ];

    protected $casts = [
        'expiresAt' => 'datetime',
        'quarantinedAt' => 'datetime',
        'lastUsedAt' => 'datetime',
    ];

    public function runtimeEnvironment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'runtimeEnvironmentId');
    }
}