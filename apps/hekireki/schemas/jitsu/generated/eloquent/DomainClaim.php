<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DomainClaim extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';
    const ZONED_DATES = ['verifiedAt', 'lastCheckedAt', 'createdAt', 'updatedAt'];

    protected $table = 'DomainClaim';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'workspaceId',
        'domain',
        'status',
        'verifiedAt',
        'verifiedVia',
        'verifiedValue',
        'lastCheckedAt',
        'lastError',
    ];

    protected $attributes = [
        'status' => 'pending',
    ];

    protected $casts = [
        'verifiedAt' => 'datetime',
        'lastCheckedAt' => 'datetime',
    ];
}