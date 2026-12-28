<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LiteLLMArtifactPageTable extends Model
{
    protected $table = 'LiteLLM_ArtifactPageTable';

    protected $primaryKey = 'artifact_id';

    protected $keyType = 'string';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'artifact_id',
        'html',
    ];

    public function artifact(): BelongsTo
    {
        return $this->belongsTo(LiteLLMArtifactTable::class, 'artifact_id');
    }
}