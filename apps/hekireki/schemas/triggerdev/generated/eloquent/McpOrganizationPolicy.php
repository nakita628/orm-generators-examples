<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Per-organization switches for remote MCP access. No row means everything is allowed. */
class McpOrganizationPolicy extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'McpOrganizationPolicy';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'organizationId',
        'allowMcp',
        'allowConnections',
        'allowPersonalTokens',
        'updatedById',
    ];

    protected $attributes = [
        'allowMcp' => true,
        'allowConnections' => true,
        'allowPersonalTokens' => true,
    ];

    protected $casts = [
        'allowMcp' => 'boolean',
        'allowConnections' => 'boolean',
        'allowPersonalTokens' => 'boolean',
    ];

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organizationId');
    }

    public function updatedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'updatedById');
    }
}