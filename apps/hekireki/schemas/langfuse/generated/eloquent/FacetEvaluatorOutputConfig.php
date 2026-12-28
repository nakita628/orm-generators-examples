<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FacetEvaluatorOutputConfig extends \Illuminate\Database\Eloquent\Model
{
    use PrismaDates;

    protected $table = 'facet_evaluator_output_configs';

    protected $primaryKey = 'evaluator_id';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'evaluator_id',
        'project_id',
        'clustering',
        'display',
    ];

    protected $attributes = [
        'clustering' => '{}',
        'display' => '{}',
    ];

    protected $casts = [
        'clustering' => 'array',
        'display' => 'array',
    ];

    public function evaluator(): BelongsTo
    {
        return $this->belongsTo(Evaluator::class, 'evaluator_id');
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class, 'project_id');
    }
}