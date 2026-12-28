<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
 * never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
 *
 * @property bool $fullAccess fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
 * resource -> "read" | "write"; a missing resource means no access.
 * @property bool $domainRestricted A separate flag so deleting the last allowed domain blocks the key instead of opening it up
 * @property string|null $replacedById Set on the old key when it is rolled
 */
class ApiKey extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'api_keys';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'projectId',
        'name',
        'hash',
        'lastFour',
        'format',
        'fullAccess',
        'permissions',
        'domainRestricted',
        'expiresAt',
        'expiryWarnedAt',
        'createdById',
        'createdByEmail',
        'lastUsedAt',
        'revokedAt',
        'revokedById',
        'revokedByEmail',
        'revokeReason',
        'replacedById',
    ];

    protected $attributes = [
        'fullAccess' => true,
        'permissions' => '{}',
        'domainRestricted' => false,
    ];

    protected $casts = [
        'format' => ApiKeyFormat::class,
        'fullAccess' => 'boolean',
        'permissions' => 'array',
        'domainRestricted' => 'boolean',
        'expiresAt' => 'datetime',
        'expiryWarnedAt' => 'datetime',
        'lastUsedAt' => 'datetime',
        'revokedAt' => 'datetime',
    ];

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'projectId');
    }

    public function createdBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'createdById');
    }

    public function revokedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'revokedById');
    }

    public function replacedBy(): BelongsTo
    {
        return $this->belongsTo(ApiKey::class, 'replacedById');
    }

    public function replaces(): HasOne
    {
        return $this->hasOne(ApiKey::class, 'replacedById');
    }

    public function domains(): HasMany
    {
        return $this->hasMany(ApiKeyDomain::class, 'apiKeyId');
    }
}