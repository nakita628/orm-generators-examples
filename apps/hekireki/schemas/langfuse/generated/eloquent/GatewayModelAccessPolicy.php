<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class GatewayModelAccessPolicy extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'gateway_model_access_policies';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'organization_id',
        'name',
        'allowed_models',
        'only_priced_models',
        'created_by',
    ];

    protected $attributes = [
        'allowed_models' => '[]',
        'only_priced_models' => false,
    ];

    protected $casts = [
        'allowed_models' => 'array',
        'only_priced_models' => 'boolean',
    ];

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id');
    }

    public function createdByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function assignments(): HasMany
    {
        return $this->hasMany(GatewayModelAccessPolicyAssignment::class, 'policy_id');
    }
}