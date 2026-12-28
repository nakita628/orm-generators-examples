<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class GatewayGuardrail extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'gateway_guardrails';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'organization_id',
        'name',
        'type',
        'action',
        'scope',
        'targets',
        'config',
        'encrypted_credentials',
        'external_id',
        'redaction_label',
        'created_by',
    ];

    protected $attributes = [
        'type' => 'REGEX',
        'scope' => 'LAST_TURN',
        'config' => '{}',
    ];

    protected $casts = [
        'type' => GatewayGuardrailType::class,
        'action' => GatewayGuardrailAction::class,
        'scope' => GatewayGuardrailScope::class,
        'targets' => AsPrismaList::class . ':' . GatewayGuardrailTarget::class,
        'config' => 'array',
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
        return $this->hasMany(GatewayGuardrailAssignment::class, 'guardrail_id');
    }
}