<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property string|null $description Optional one-line note the creator adds to say what the key is for.
 * @property list<string> $allowed_ip_ranges CIDR ranges this key may be used from. Empty means any IP.
 * @property \Carbon\CarbonInterface|null $quarantined_at Set when the key is known to be compromised. A quarantined key can only trigger
 * tasks, and stops working entirely at `quarantineExpiresAt`.
 */
class ApiKey extends Model
{
    use PrismaDates;

    protected $table = 'api_keys';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'name',
        'key_hash',
        'last_four',
        'description',
        'runtime_environment_id',
        'created_by_user_id',
        'issued_by',
        'preset_id',
        'scopes',
        'allowed_ip_ranges',
        'last_used_at',
        'last_used_ip',
        'revoked_at',
        'expires_at',
        'quarantined_at',
        'quarantine_expires_at',
    ];

    protected $attributes = [
        'issued_by' => 'USER',
    ];

    protected $casts = [
        'issued_by' => ApiKeyIssuer::class,
        'scopes' => AsPrismaList::class,
        'allowed_ip_ranges' => AsPrismaList::class,
        'last_used_at' => 'datetime',
        'revoked_at' => 'datetime',
        'expires_at' => 'datetime',
        'quarantined_at' => 'datetime',
        'quarantine_expires_at' => 'datetime',
    ];

    public function runtimeEnvironment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'runtime_environment_id');
    }

    public function createdBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by_user_id');
    }
}