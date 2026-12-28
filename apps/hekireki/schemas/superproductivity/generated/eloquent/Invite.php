<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Sign-up link the owner of a server without SMTP creates; see
 * src/private-install/private-install.store.ts. Redeeming deletes the row.
 */
class Invite extends Model
{
    protected $table = 'invites';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id',
        'token_hash',
        'created_by',
        'created_at',
        'expires_at',
    ];

    protected $casts = [
        'created_by' => 'integer',
        'created_at' => 'integer',
        'expires_at' => 'integer',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}