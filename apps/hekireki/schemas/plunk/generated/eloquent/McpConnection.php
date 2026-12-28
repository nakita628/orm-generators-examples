<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
 * project still applies on top, and is checked on every request.
 *
 * @property bool $allProjects allProjects includes projects the user joins or creates later. Otherwise only `projects`.
 */
class McpConnection extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = null;

    protected $table = 'mcp_connections';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'grantId',
        'userId',
        'clientId',
        'clientName',
        'allProjects',
        'readOnly',
        'canCreateProjects',
        'lastUsedAt',
        'revokedAt',
    ];

    protected $attributes = [
        'allProjects' => false,
        'readOnly' => false,
        'canCreateProjects' => false,
    ];

    protected $casts = [
        'allProjects' => 'boolean',
        'readOnly' => 'boolean',
        'canCreateProjects' => 'boolean',
        'lastUsedAt' => 'datetime',
        'revokedAt' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'userId');
    }

    public function projects(): HasMany
    {
        return $this->hasMany(McpConnectionProject::class, 'connectionId');
    }
}