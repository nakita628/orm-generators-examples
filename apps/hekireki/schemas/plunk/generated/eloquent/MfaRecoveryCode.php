<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
 * TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
 * and lets a submitted code be found with one indexed lookup.
 */
class MfaRecoveryCode extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'mfa_recovery_codes';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'userId',
        'codeHash',
        'usedAt',
    ];

    protected $casts = [
        'usedAt' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'userId');
    }
}