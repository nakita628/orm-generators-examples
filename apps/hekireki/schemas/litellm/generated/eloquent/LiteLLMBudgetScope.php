<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LiteLLMBudgetScope extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    protected $table = 'LiteLLM_BudgetScope';

    protected $primaryKey = 'scope_id';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'budget_id',
        'anchor_type',
        'anchor_id',
        'match',
        'group_by',
        'created_by',
        'updated_by',
    ];

    protected $casts = [
        'match' => 'array',
        'group_by' => AsPrismaList::class,
    ];

    public function budget(): BelongsTo
    {
        return $this->belongsTo(LiteLLMBudgetTable::class, 'budget_id');
    }
}