<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * The owner of a server without SMTP: at most one row (the CHECK on
 * `singleton` lives in the migration). Set at owner setup or by
 * scripts/set-owner.ts; deleting the owner's account empties it.
 */
class InstallOwner extends Model
{
    protected $table = 'install_owner';

    protected $primaryKey = 'singleton';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'singleton',
        'user_id',
    ];

    protected $attributes = [
        'singleton' => true,
    ];

    protected $casts = [
        'user_id' => 'integer',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}