<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * @property bool $isSecret If true, the value is secret and cannot be revealed
 * @property bool $availableInRuns Read through `effectiveAvailability`, which applies Agent Vault and Development.
 */
class EnvironmentVariableValue extends Model
{
    use PrismaDates;

    const CREATED_AT = 'createdAt';
    const UPDATED_AT = 'updatedAt';

    protected $table = 'EnvironmentVariableValue';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'valueReferenceId',
        'variableId',
        'environmentId',
        'isSecret',
        'isProxyOnly',
        'proxyConfig',
        'availableInRuns',
        'availableInBuilds',
        'version',
        'lastUpdatedBy',
    ];

    protected $attributes = [
        'isSecret' => false,
        'isProxyOnly' => false,
        'availableInRuns' => true,
        'availableInBuilds' => true,
        'version' => 1,
    ];

    protected $casts = [
        'isSecret' => 'boolean',
        'isProxyOnly' => 'boolean',
        'proxyConfig' => 'array',
        'availableInRuns' => 'boolean',
        'availableInBuilds' => 'boolean',
        'version' => 'integer',
        'lastUpdatedBy' => 'array',
    ];

    public function valueReference(): BelongsTo
    {
        return $this->belongsTo(SecretReference::class, 'valueReferenceId');
    }

    public function variable(): BelongsTo
    {
        return $this->belongsTo(EnvironmentVariable::class, 'variableId');
    }

    public function environment(): BelongsTo
    {
        return $this->belongsTo(RuntimeEnvironment::class, 'environmentId');
    }
}