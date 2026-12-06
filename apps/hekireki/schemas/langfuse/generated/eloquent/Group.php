<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Group extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'groups';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'org_id',
        'display_name',
        'external_id',
        'source',
    ];

    protected $casts = [
        'source' => GroupSource::class,
    ];

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'org_id');
    }

    public function members(): HasMany
    {
        return $this->hasMany(GroupMembership::class, 'group_id');
    }

    public function roleAssignments(): HasMany
    {
        return $this->hasMany(RoleAssignment::class, 'group_id');
    }

    public function gatewaySpendLimits(): HasMany
    {
        return $this->hasMany(GatewaySpendLimit::class, 'group_id');
    }

    public function gatewayGuardrailAssignments(): HasMany
    {
        return $this->hasMany(GatewayGuardrailAssignment::class, 'group_id');
    }

    public function gatewayModelAccessPolicyAssignments(): HasMany
    {
        return $this->hasMany(GatewayModelAccessPolicyAssignment::class, 'group_id');
    }
}