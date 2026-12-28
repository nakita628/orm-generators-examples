<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A second factor a user signs in with. Kept off the User row because UserService caches whole
 * users in Redis, and secrets must not be copied there. One row per factor: at most one
 * authenticator app, and any number of passkeys.
 */
class MfaFactor extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'mfa_factors';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'userId',
        'type',
        'secret',
        'lastUsedStep',
        'credentialId',
        'publicKey',
        'counter',
        'transports',
        'name',
        'verifiedAt',
        'lastUsedAt',
    ];

    protected $casts = [
        'type' => MfaFactorType::class,
        'lastUsedStep' => 'integer',
        'publicKey' => AsBytes::class,
        'counter' => 'integer',
        'transports' => AsPrismaList::class,
        'verifiedAt' => 'datetime',
        'lastUsedAt' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'userId');
    }
}