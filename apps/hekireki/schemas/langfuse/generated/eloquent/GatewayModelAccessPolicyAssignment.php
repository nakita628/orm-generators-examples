<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class GatewayModelAccessPolicyAssignment extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    const UPDATED_AT = null;

    protected $table = 'gateway_model_access_policy_assignments';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'policy_id',
        'organization_id',
        'scope',
        'api_key_id',
        'user_id',
        'group_id',
    ];

    protected $casts = [
        'scope' => GatewayModelAccessAssignmentScope::class,
    ];

    public function policy(): BelongsTo
    {
        return $this->belongsTo(GatewayModelAccessPolicy::class, 'policy_id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id');
    }

    public function apiKey(): BelongsTo
    {
        return $this->belongsTo(ApiKey::class, 'api_key_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function group(): BelongsTo
    {
        return $this->belongsTo(Group::class, 'group_id');
    }
}