<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PendingWorkspaceCleanup extends Model
{
    use PrismaDates;

    protected $table = 'PendingWorkspaceCleanup';

    protected $primaryKey = 'workspaceId';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'workspaceId',
        'requestedById',
        'claimableCustomPlanId',
        'checkoutExpiresAt',
        'stripeIds',
        'stripeIdToRecheck',
        'stripeRecheckAt',
        'hasFilesToDelete',
        'workflowId',
        'claimedUntil',
    ];

    protected $casts = [
        'checkoutExpiresAt' => 'datetime',
        'stripeIds' => 'array',
        'stripeRecheckAt' => 'datetime',
        'hasFilesToDelete' => 'boolean',
        'claimedUntil' => 'datetime',
    ];
}