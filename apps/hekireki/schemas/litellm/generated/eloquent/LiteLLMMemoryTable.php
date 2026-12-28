<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;

class LiteLLMMemoryTable extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    protected $table = 'LiteLLM_MemoryTable';

    protected $primaryKey = 'memory_id';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'vector_key',
        'embedding_model',
        'embedding',
        'scope',
        'scope_id',
        'key',
        'value',
        'metadata',
        'user_id',
        'team_id',
        'created_by',
        'updated_by',
    ];

    protected $casts = [
        'embedding' => AsPrismaList::class . ':float',
        'metadata' => 'array',
    ];
}