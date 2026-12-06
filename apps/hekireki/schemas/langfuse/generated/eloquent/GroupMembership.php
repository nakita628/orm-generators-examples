<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class GroupMembership extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    const UPDATED_AT = null;

    protected $table = 'group_memberships';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'group_id',
        'org_membership_id',
    ];

    public function group(): BelongsTo
    {
        return $this->belongsTo(Group::class, 'group_id');
    }

    public function organizationMembership(): BelongsTo
    {
        return $this->belongsTo(OrganizationMembership::class, 'org_membership_id');
    }
}