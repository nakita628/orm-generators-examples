<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LiteLLMResourceDiscoverySource extends Model
{
    use PrismaDates;

    const ZONED_DATES = ['due', 'retry_after', 'expires', 'attempted', 'successful_finish'];

    protected $table = 'LiteLLM_ResourceDiscoverySource';

    protected $primaryKey = 'source_id';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'source_id',
        'name',
        'credential_name',
        'scope',
        'provider',
        'resource_type',
        'account',
        'project',
        'region',
        'project_number',
        'revision',
        'inventory_revision',
        'interval_seconds',
        'crashes',
        'failures',
        'state',
        'due',
        'retry_after',
        'scan_id',
        'expires',
        'attempted',
        'successful_finish',
        'result',
        'error',
    ];

    protected $attributes = [
        'revision' => 1,
        'inventory_revision' => 0,
        'crashes' => 0,
        'failures' => 0,
        'state' => 'active',
    ];

    protected $casts = [
        'revision' => 'integer',
        'inventory_revision' => 'integer',
        'interval_seconds' => 'integer',
        'crashes' => 'integer',
        'failures' => 'integer',
        'due' => 'datetime',
        'retry_after' => 'datetime',
        'expires' => 'datetime',
        'attempted' => 'datetime',
        'successful_finish' => 'datetime',
    ];

    public function inventory(): HasMany
    {
        return $this->hasMany(LiteLLMResourceDiscoveryInventory::class, 'source_id');
    }
}