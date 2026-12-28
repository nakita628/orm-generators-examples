<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasVersion4Uuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class LiteLLMArtifactTable extends Model
{
    use HasVersion4Uuids;
    use PrismaDates;

    protected $table = 'LiteLLM_ArtifactTable';

    protected $primaryKey = 'artifact_id';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'user_id',
        'team_id',
        'title',
        'visibility',
        'format',
        'storage_url',
    ];

    protected $attributes = [
        'visibility' => 'private',
        'format' => 'html',
    ];

    public function owner(): BelongsTo
    {
        return $this->belongsTo(LiteLLMUserTable::class, 'user_id');
    }

    public function team(): BelongsTo
    {
        return $this->belongsTo(LiteLLMTeamTable::class, 'team_id');
    }

    public function shares(): HasMany
    {
        return $this->hasMany(LiteLLMArtifactShareTable::class, 'artifact_id');
    }

    public function pages(): HasMany
    {
        return $this->hasMany(LiteLLMArtifactPageTable::class, 'artifact_id');
    }

    public function comments(): HasMany
    {
        return $this->hasMany(LiteLLMArtifactCommentTable::class, 'artifact_id');
    }
}