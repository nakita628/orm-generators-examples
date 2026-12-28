<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class GatewayMcpServer extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'gateway_mcp_servers';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'organization_id',
        'type',
        'name',
        'url',
        'auth_type',
        'auth_header_name',
        'auth_header_prefix',
        'oauth_config',
        'encrypted_credential',
        'disabled_capabilities',
        'instructions',
        'virtual_sources',
        'created_by',
    ];

    protected $attributes = [
        'type' => 'REMOTE',
        'auth_type' => 'NONE',
    ];

    protected $casts = [
        'type' => GatewayMcpServerType::class,
        'auth_type' => GatewayMcpAuthType::class,
        'oauth_config' => 'array',
        'disabled_capabilities' => AsPrismaList::class . ':' . GatewayMcpCapability::class,
        'virtual_sources' => 'array',
    ];

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id');
    }

    public function createdByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function userCredentials(): HasMany
    {
        return $this->hasMany(GatewayMcpUserCredential::class, 'server_id');
    }
}