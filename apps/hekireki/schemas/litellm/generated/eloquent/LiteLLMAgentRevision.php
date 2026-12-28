<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;

class LiteLLMAgentRevision extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    const UPDATED_AT = null;
    const ZONED_DATES = ['team_created_at', 'created_at', 'decided_at'];

    protected $table = 'LiteLLM_AgentRevision';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'resource_type',
        'resource_id',
        'team_id',
        'team_created_at',
        'kind',
        'made_from',
        'version',
        'restored_from',
        'status',
        'created_by',
        'decided_by',
        'decided_at',
        'note',
        'config',
    ];

    protected $attributes = [
        'resource_type' => 'agent',
    ];

    protected $casts = [
        'team_created_at' => 'datetime',
        'made_from' => 'integer',
        'version' => 'integer',
        'restored_from' => 'integer',
        'decided_at' => 'datetime',
    ];
}