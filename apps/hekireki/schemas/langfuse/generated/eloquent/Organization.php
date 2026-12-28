<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Organization extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'organizations';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'name',
        'cloud_config',
        'metadata',
        'cloud_billing_cycle_anchor',
        'cloud_billing_cycle_updated_at',
        'cloud_current_cycle_usage',
        'cloud_free_tier_usage_threshold_state',
        'ai_features_enabled',
        'ai_telemetry_enabled',
        'access_audit_log_enabled',
        'public_sharing_disabled',
        'feature_flag_org_defaults',
        'sfdc_org_id',
    ];

    protected $attributes = [
        'ai_features_enabled' => false,
        'ai_telemetry_enabled' => true,
        'access_audit_log_enabled' => false,
        'public_sharing_disabled' => false,
    ];

    protected $casts = [
        'cloud_config' => 'array',
        'metadata' => 'array',
        'cloud_billing_cycle_anchor' => 'datetime',
        'cloud_billing_cycle_updated_at' => 'datetime',
        'cloud_current_cycle_usage' => 'integer',
        'ai_features_enabled' => 'boolean',
        'ai_telemetry_enabled' => 'boolean',
        'access_audit_log_enabled' => 'boolean',
        'public_sharing_disabled' => 'boolean',
        'feature_flag_org_defaults' => AsPrismaList::class,
    ];

    public function save(array $options = [])
    {
        if (! $this->exists) {
            if (! array_key_exists('cloud_billing_cycle_anchor', $this->attributes)) {
                $this->setAttribute('cloud_billing_cycle_anchor', $this->freshTimestamp());
            }
        }

        return parent::save($options);
    }

    public function gatewayConfig(): HasOne
    {
        return $this->hasOne(GatewayConfig::class, 'organization_id');
    }

    public function topicConfig(): HasOne
    {
        return $this->hasOne(TopicConfig::class, 'organization_id');
    }

    public function blobStorageIntegration(): HasOne
    {
        return $this->hasOne(BlobStorageIntegration::class, 'org_id');
    }

    public function organizationMemberships(): HasMany
    {
        return $this->hasMany(OrganizationMembership::class, 'org_id');
    }

    public function projects(): HasMany
    {
        return $this->hasMany(Project::class, 'org_id');
    }

    public function MembershipInvitation(): HasMany
    {
        return $this->hasMany(MembershipInvitation::class, 'org_id');
    }

    public function ApiKey(): HasMany
    {
        return $this->hasMany(ApiKey::class, 'organization_id');
    }

    public function surveys(): HasMany
    {
        return $this->hasMany(Survey::class, 'org_id');
    }

    public function cloudSpendAlerts(): HasMany
    {
        return $this->hasMany(CloudSpendAlert::class, 'org_id');
    }

    public function verifiedDomains(): HasMany
    {
        return $this->hasMany(VerifiedDomain::class, 'organization_id');
    }

    public function gatewayAiConnections(): HasMany
    {
        return $this->hasMany(GatewayAiConnection::class, 'organization_id');
    }

    public function gatewaySpendLimits(): HasMany
    {
        return $this->hasMany(GatewaySpendLimit::class, 'organization_id');
    }

    public function gatewayGuardrails(): HasMany
    {
        return $this->hasMany(GatewayGuardrail::class, 'organization_id');
    }

    public function gatewayGuardrailAssignments(): HasMany
    {
        return $this->hasMany(GatewayGuardrailAssignment::class, 'organization_id');
    }

    public function gatewayPolicies(): HasMany
    {
        return $this->hasMany(GatewayPolicy::class, 'organization_id');
    }

    public function gatewayPolicyAssignments(): HasMany
    {
        return $this->hasMany(GatewayPolicyAssignment::class, 'organization_id');
    }

    public function gatewayVirtualModels(): HasMany
    {
        return $this->hasMany(GatewayVirtualModel::class, 'organization_id');
    }

    public function gatewayMcpServers(): HasMany
    {
        return $this->hasMany(GatewayMcpServer::class, 'organization_id');
    }

    public function gatewayMcpUserCredentials(): HasMany
    {
        return $this->hasMany(GatewayMcpUserCredential::class, 'organization_id');
    }

    public function organizationLlmApiKeys(): HasMany
    {
        return $this->hasMany(LlmApiKeys::class, 'organization_id');
    }

    public function models(): HasMany
    {
        return $this->hasMany(Model::class, 'organization_id');
    }

    public function roleAssignments(): HasMany
    {
        return $this->hasMany(RoleAssignment::class, 'org_id');
    }

    public function groups(): HasMany
    {
        return $this->hasMany(Group::class, 'org_id');
    }
}