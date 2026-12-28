<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class User extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'users';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'email',
        'password',
        'type',
        'emailVerified',
        'termsAcceptedAt',
        'termsVersion',
    ];

    protected $attributes = [
        'emailVerified' => false,
    ];

    protected $casts = [
        'type' => AuthMethod::class,
        'emailVerified' => 'boolean',
        'termsAcceptedAt' => 'datetime',
    ];

    public function memberships(): HasMany
    {
        return $this->hasMany(Membership::class, 'userId');
    }

    public function mfaFactors(): HasMany
    {
        return $this->hasMany(MfaFactor::class, 'userId');
    }

    public function mfaRecoveryCodes(): HasMany
    {
        return $this->hasMany(MfaRecoveryCode::class, 'userId');
    }

    public function apiKeysCreated(): HasMany
    {
        return $this->hasMany(ApiKey::class, 'createdById');
    }

    public function apiKeysRevoked(): HasMany
    {
        return $this->hasMany(ApiKey::class, 'revokedById');
    }

    public function mcpConnections(): HasMany
    {
        return $this->hasMany(McpConnection::class, 'userId');
    }
}