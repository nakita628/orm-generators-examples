<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class BlobStorageIntegration extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'blob_storage_integrations';

    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'scope',
        'project_id',
        'org_id',
        'type',
        'bucket_name',
        'prefix',
        'auth_type',
        'access_key_id',
        'secret_access_key',
        'role_arn',
        'external_id',
        'region',
        'endpoint',
        'force_path_style',
        'next_sync_at',
        'last_sync_at',
        'enabled',
        'export_frequency',
        'file_type',
        'export_mode',
        'export_start_date',
        'export_source',
        'export_field_groups',
        'compressed',
        'export_tuning',
        'run_started_at',
        'backfill',
        'last_error',
        'last_error_at',
        'last_failure_notification_sent_at',
    ];

    protected $attributes = [
        'scope' => 'PROJECT',
        'auth_type' => 'ACCESS_KEYS',
        'file_type' => 'CSV',
        'export_mode' => 'FULL_HISTORY',
        'compressed' => true,
        'backfill' => true,
    ];

    protected $casts = [
        'scope' => BlobStorageIntegrationScope::class,
        'type' => BlobStorageIntegrationType::class,
        'auth_type' => StorageIntegrationAuthType::class,
        'force_path_style' => 'boolean',
        'next_sync_at' => 'datetime',
        'last_sync_at' => 'datetime',
        'enabled' => 'boolean',
        'file_type' => BlobStorageIntegrationFileType::class,
        'export_mode' => BlobStorageExportMode::class,
        'export_start_date' => 'datetime',
        'export_source' => AnalyticsIntegrationExportSource::class,
        'export_field_groups' => AsPrismaList::class,
        'compressed' => 'boolean',
        'export_tuning' => 'array',
        'run_started_at' => 'datetime',
        'backfill' => 'boolean',
        'last_error_at' => 'datetime',
        'last_failure_notification_sent_at' => 'datetime',
    ];

    protected function insertAndSetId(Builder $query, $attributes)
    {
        $base = $query->getQuery();
        $base->applyBeforeQueryCallbacks();
        $connection = $base->getConnection();
        $connection->recordsHaveBeenModified();
        $keyName = $this->getKeyName();
        $row = $connection->selectFromWriteConnection(
            $base->getGrammar()->compileInsertGetId($base, $attributes, $keyName),
            $base->cleanBindings($attributes),
        )[0];
        $this->setAttribute($keyName, is_object($row) ? $row->{$keyName} : $row[$keyName]);
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'project_id');
    }

    public function org(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'org_id');
    }
}