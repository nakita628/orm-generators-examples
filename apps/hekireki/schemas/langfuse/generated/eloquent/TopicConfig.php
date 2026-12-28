<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TopicConfig extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'topic_configs';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'id',
        'created_by',
        'updated_by',
        'project_id',
        'organization_id',
        'max_sampling_rate',
        'enabled',
        'blocked_at',
        'block_reason',
        'block_message',
        'summary_llm_api_key_id',
        'summary_model',
        'summary_model_params',
        'embedding_llm_api_key_id',
        'embedding_model',
        'embedding_dimensions',
        'clustering_llm_api_key_id',
        'clustering_model',
        'clustering_model_params',
    ];

    protected $attributes = [
        'enabled' => false,
        'embedding_dimensions' => 1024,
    ];

    protected $casts = [
        'max_sampling_rate' => 'float',
        'enabled' => 'boolean',
        'blocked_at' => 'datetime',
        'block_reason' => EvaluatorBlockReason::class,
        'summary_model_params' => 'array',
        'embedding_dimensions' => 'integer',
        'clustering_model_params' => 'array',
    ];

    public function createdByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function updatedByUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'updated_by');
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'project_id');
    }

    public function organization(): BelongsTo
    {
        return $this->belongsTo(Organization::class, 'organization_id');
    }

    public function summaryLlmApiKey(): BelongsTo
    {
        return $this->belongsTo(LlmApiKeys::class, 'summary_llm_api_key_id');
    }

    public function embeddingLlmApiKey(): BelongsTo
    {
        return $this->belongsTo(LlmApiKeys::class, 'embedding_llm_api_key_id');
    }

    public function clusteringLlmApiKey(): BelongsTo
    {
        return $this->belongsTo(LlmApiKeys::class, 'clustering_llm_api_key_id');
    }
}